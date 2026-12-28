extends RefCounted
# Grotte des Premieres Mains : quatre salles, du sud au nord.
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Grotte des Premières Mains", "taille": 120.0, "pas": 0.5, "base": 6.5, "houle": 1.5, "eau": -0.45, "depart": Vector3(0, 0, 48), "musique": "grotte", "bord": 999.0, "sombre": true, "palette": "grotte", "musique_fin": "vallee",
	"abri": ["auroch", Vector2(0, -39), 21.0, "vallee", Vector3(10, 0, -66)],
	"noirs": [[Vector2(0, 24), 9.5, "pg1"]],
	"formes": [
		["fosse", V.call(0, 46), 7.5, 0.0], ["couloir", V.call(0, 46), V.call(0, 24), 1.8, 0.0], ["fosse", V.call(0, 24), 9.0, 0.0],
		["couloir", V.call(0, 24), V.call(0, -4), 1.8, 0.0], ["fosse", V.call(0, -4), 11.0, 0.0], ["riviere", [V.call(-13, -4), V.call(13, -4)], 4.2, -2.8],
		["couloir", V.call(0, -13), V.call(0, -36), 1.8, 0.0], ["fosse", V.call(0, -40), 13.0, 0.0],
		["fosse", V.call(13, 46), 3.0, 0.0], ["couloir", V.call(6, 46), V.call(12, 46), 1.4, 0.0],
		["chemin", [V.call(0, 50), V.call(0, 6)], 1.4], ["place", V.call(0, -40), 6.0],
	],
	"decor": {"stalagmite": 70, "champignon": 24, "rocher": 14, "fougere": 16},
	"libre": [[V.call(0, 51.2), 3.0], [V.call(0, 47), 4.0], [V.call(0, 24), 6.5], [V.call(0, -11), 4.5], [V.call(0, 3), 4.0], [V.call(0, -40), 11.5], [V.call(13, 46), 2.0]],
	"objets": [
		{"g": "passage", "id": "sortie", "p": V.call(0, 51.5), "a": PI, "vers": "vallee", "mains": 0, "entrer": "Sortir de la grotte", "arrive": Vector3(10, 0, -66), "cap": 0.0},
		{"g": "source", "id": "champilampe", "p": V.call(-3.5, 44)}, {"g": "ambre", "p": V.call(13, 46)}, {"g": "ambre", "p": V.call(6.5, 24)}, {"g": "ambre", "p": V.call(-9, -4), "h": 0.35},
		{"g": "fresque", "img": "fresque_mains", "p": V.call(-3.6, 39.6), "h": 2.0, "a": 0.55, "l": 3.4},
		{"g": "panneau", "p": V.call(3.2, 42.5), "a": -0.5, "txt": ["Ici, les tout premiers humains ont posé leurs mains.", "Dans le noir, deux yeux de cristal dorment. La lumière les réveille."]},
		{"g": "oeil", "id": "o1", "p": V.call(-6.4, 23), "a": 1.4}, {"g": "oeil", "id": "o2", "p": V.call(6.0, 20.5), "a": -1.0}, {"g": "porte", "id": "pg1", "cond": ["o1", "o2"], "p": V.call(0, 12.6)},
		{"g": "dalle", "id": "dg", "p": V.call(5.4, -10.4)}, {"g": "porte", "id": "pg2", "cond": ["dg"], "p": V.call(0, -17.5), "tenue": false, "libre": "auroch"}, {"g": "camp", "id": "campg", "p": V.call(-5.6, -10.6), "n": 2, "r": 4.6},
		{"g": "oeuf", "id": "oeuf_grotte", "don": "ambres", "p": V.call(-5.6, -10.8), "a": 0.6, "cond": ["campg"]},
		{"g": "decor", "m": "champilampe", "p": V.call(4.6, 49.5), "r": 0.3, "s": 1.5, "lum": "#6ff5e0"}, {"g": "decor", "m": "champilampe", "p": V.call(-8.4, 1.2), "r": 0.3, "s": 1.7, "lum": "#6ff5e0"}, {"g": "decor", "m": "champilampe", "p": V.call(8.2, 1.6), "r": 0.3, "s": 1.3, "lum": "#ff9ad8"},
		{"g": "decor", "m": "champilampe", "p": V.call(-10.2, -36), "r": 0.3, "s": 2.0, "lum": "#ff9ad8"}, {"g": "decor", "m": "champilampe", "p": V.call(10.4, -38), "r": 0.3, "s": 1.8, "lum": "#6ff5e0"}, {"g": "decor", "m": "champilampe", "p": V.call(-6.5, -50), "r": 0.3, "s": 1.6, "lum": "#6ff5e0"}, {"g": "decor", "m": "champilampe", "p": V.call(6.6, -50), "r": 0.3, "s": 2.1, "lum": "#ff9ad8"},
		{"g": "fresque", "img": "fresque_mammouth", "p": V.call(0, -52.4), "h": 3.0, "a": 0.0, "l": 6.5}, {"g": "fresque", "img": "fresque_soleil", "p": V.call(10.6, -1.5), "h": 2.6, "a": -1.4, "l": 2.6},
		{"g": "boss", "id": "auroch", "p": V.call(0, -45)},
	]}

static func objectif(m: Monde) -> String:
	if Etat.fait("auroch"): return "Ressors de la grotte"
	if not m.est_actif("pg1"): return "Réveille les deux yeux de cristal avec de la lumière"
	return "Avance au fond de la grotte" if m.heros.global_position.z > -26 else "Rends ses couleurs à l'Auroch Blanc"

static func gardien_soigne(m: Monde) -> void:
	m.hud.gain("L'Auroch a retrouvé ses couleurs !", "Dehors, le Blanc recule. La vallée est sauvée.")
	m.plus_tard(5.0, func() -> void: m.hud.parler("Ougo", ["Tu étais tout pâle, gros copain. C'est le Blanc qui t'avait mangé tes couleurs ?", "Il y a d'autres terres effacées, là-bas… Ma main n'a pas fini de peindre !"], func() -> void: m.jeu.aller("vallee", Vector3(10, 0, -66), 0.0)))
