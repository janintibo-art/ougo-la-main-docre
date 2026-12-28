extends RefCounted
# L'interieur de l'Arbre-Mere : le puits de seve, le lac rouge, la salle des Grignotes, puis le Cerf aux Mille Bois.
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Le Cœur de l'Arbre-Mère", "taille": 120.0, "pas": 0.5, "base": 19.0, "houle": 1.5, "eau": -0.45, "depart": Vector3(0, 0, 48), "musique": "arbremere", "musique_fin": "foret", "bord": 999.0, "sombre": true, "plafond": 18.0, "palette": "arbre",
	"abri": ["cerf", Vector2(34, 4), 19.0, "foret", Vector3(34, 0, -31)], "reprises": [["porte_a", Vector3(34, 0, -17.5)]],
	"buts": [["fleur_n", "fleur", "#ffd23f"], ["fleur_s", "fleur", "#ff6f9f"], ["fleur_e", "fleur", "#6fb8ff"]],
	"formes": [
		["fosse", V.call(0, 46), 7.5, 0.0], ["couloir", V.call(0, 46), V.call(0, 28), 1.9, 0.0],
		# 1. le puits de seve : une corniche a 7,60 m
		["fosse", V.call(0, 22), 9.0, 0.0], ["couloir", V.call(0, 12.4), V.call(0, -2), 2.3, 7.6],
		# 2. le lac rouge : un pilier, une ecorce, puis un couloir a 15 m et la grande glissade
		["couloir", V.call(0, -18), V.call(0, -30), 2.2, 15.0], ["rampe", V.call(0, -30), 15.0, V.call(25, -36), 0.0, 1.9], ["fosse", V.call(0, -10), 10.0, -3.4], ["fosse", V.call(0, -10), 3.3, 7.6],
		# 3. la salle des Grignotes
		["fosse", V.call(34, -36), 10.0, 0.0], ["couloir", V.call(34, -28), V.call(34, -12), 1.9, 0.0],
		# 4. la clairiere du Cerf
		["fosse", V.call(34, 4), 17.0, 0.0],
		["chemin", [V.call(0, 50), V.call(0, 18)], 1.4], ["place", V.call(0, 22), 4.0], ["chemin", [V.call(0, 14), V.call(0, 0)], 1.0], ["chemin", [V.call(0, -20), V.call(0, -30), V.call(25, -36), V.call(34, -36), V.call(34, -12)], 1.3], ["place", V.call(34, 4), 11.0],
	],
	"decor": {"lueurs": 170, "champignon": 46, "crosse": 34, "fougere": 30, "clochette": 26},
	"libre": [[V.call(0, 51.2), 3.0], [V.call(0, 47), 4.0], [V.call(0, 22), 6.5], [V.call(34, -36), 8.0], [V.call(34, -20), 3.0], [V.call(34, 4), 14.8]],
	"objets": [
		{"g": "passage", "id": "sortie_a", "p": V.call(0, 51.5), "a": PI, "vers": "foret", "mains": 0, "entrer": "Ressortir de l'Arbre-Mère", "arrive": Vector3(34, 0, -31), "cap": 0.0},
		{"g": "panneau", "p": V.call(3.4, 43.6), "a": -0.5, "txt": ["Ici bat le cœur de la forêt. La sève y monte, et tout monte avec elle.", "« Le Cerf aux Mille Bois ne craint rien sur ses quatre pattes. Mais s'il n'a plus de sol… »"]},
		{"g": "terreau", "id": "t_puits", "p": V.call(0, 17.0)}, {"g": "ambre", "p": V.call(-6, 25)}, {"g": "ambre", "p": V.call(0, 6), "h": 7.6},
		{"g": "ecorce", "p": V.call(0, -19.45), "h": 7.6, "a": 0.0, "haut": 7.4}, {"g": "panneau", "p": V.call(1.1, 5.6), "h": 7.6, "a": 0.2, "txt": ["Un lac de sève, un pilier, et l'écorce de l'autre côté.", "Quand l'ocre manque, la plus vieille peinture s'efface. Tu n'as plus besoin du pont que tu as passé."]}, {"g": "ambre", "p": V.call(0, -26), "h": 15.0},
		{"g": "camp", "id": "camp_a", "m": "grignote", "p": V.call(33, -34), "n": 3, "r": 9.5}, {"g": "decor", "m": "polypore", "p": V.call(34, -45.0), "h": 7.3, "r": 0.0}, {"g": "oeil", "id": "oa", "fait": "porte_a", "p": V.call(34, -44.8), "h": 7.33, "lum": 4.2}, {"g": "terreau", "id": "t_salle", "p": V.call(34, -42.4)}, {"g": "dalle", "id": "da", "p": V.call(40.4, -34)}, {"g": "porte", "id": "porte_a", "cond": ["oa", "da"], "p": V.call(34, -21.5)},
		{"g": "panneau", "p": V.call(27.6, -41), "a": 0.8, "txt": ["Chasse d'abord les Grignotes : un Raptounet leur fait passer l'appétit.", "Ensuite, une lumière en haut, un poids en bas."]}, {"g": "oeuf", "id": "oeuf_arbre", "don": "ambres", "p": V.call(40.6, -39.8), "a": -0.8, "cond": ["camp_a"]},
		{"g": "decor", "m": "champilampe", "p": V.call(-5.4, 49), "r": 0.3, "s": 1.6, "lum": "#ffd0a0"}, {"g": "decor", "m": "champilampe", "p": V.call(-7.4, 25.6), "r": 0.3, "s": 1.8, "lum": "#ffb8a0"}, {"g": "decor", "m": "champilampe", "p": V.call(7.4, 18.6), "r": 0.3, "s": 1.5, "lum": "#ffe2a8"}, {"g": "decor", "m": "champilampe", "p": V.call(-1.7, 8), "h": 7.6, "r": 0.3, "s": 1.2, "lum": "#ffd0a0"},
		{"g": "decor", "m": "champilampe", "p": V.call(-2.0, -10.8), "h": 7.6, "r": 0.3, "s": 1.1, "lum": "#ffe2a8"}, {"g": "decor", "m": "champilampe", "p": V.call(1.7, -28.6), "h": 15.0, "r": 0.3, "s": 1.2, "lum": "#ffd0a0"}, {"g": "decor", "m": "champilampe", "p": V.call(41.6, -30.4), "r": 0.3, "s": 1.7, "lum": "#ffd0a0"}, {"g": "decor", "m": "champilampe", "p": V.call(26.4, -31.6), "r": 0.3, "s": 1.5, "lum": "#ffe2a8"},
		{"g": "decor", "m": "champilampe", "p": V.call(20.2, -4.0), "r": 0.3, "s": 2.2, "lum": "#ffd0a0"}, {"g": "decor", "m": "champilampe", "p": V.call(47.8, -4.0), "r": 0.3, "s": 2.2, "lum": "#ffe2a8"}, {"g": "decor", "m": "champilampe", "p": V.call(21.4, 14.4), "r": 0.3, "s": 2.0, "lum": "#ffe2a8"}, {"g": "decor", "m": "champilampe", "p": V.call(46.6, 14.4), "r": 0.3, "s": 2.4, "lum": "#ffd0a0"},
		{"g": "fresque", "img": "fresque_mains", "p": V.call(-6.8, 47), "h": 2.4, "a": 1.5, "l": 2.4},
		{"g": "boss", "id": "cerf", "p": V.call(34, 4)},
	]}

static func objectif(m: Monde) -> String:
	var p: Vector3 = m.heros.global_position
	if Etat.fait("cerf"): return "Ressors de l'Arbre-Mère"
	if p.x > 15 and p.z > -14: return "Peins un bloc à ses pieds, monte dessus et pose ta main" if m.boss.etat == "perche" else "Soulève le Cerf, puis rends-lui ses couleurs"
	if p.x > 20: return "Avance vers la clairière du Cerf" if m.est_actif("porte_a") else ("Éclaire l'œil d'en haut et pèse sur la dalle" if Etat.fait("camp_a") else "Chasse les Grignotes avec un Raptounet")
	if p.z > 12: return "Atteins la corniche, en haut du puits de sève"
	return "Passe le lac de sève et grimpe à l'écorce" if p.z > -19 else "Laisse-toi glisser vers le cœur de l'arbre"

static func gardien_soigne(m: Monde) -> void:
	m.hud.gain("Le Cerf a retrouvé ses couleurs !", "Au-dessus de toi, l'Arbre-Mère ouvre les yeux.")
	m.plus_tard(5.0, func() -> void: m.hud.parler("Ougo", ["Doucement, grand Cerf. Tu portes toute une forêt sur la tête, toi !", "Tu sens cette odeur ? Ça repousse partout. Viens, on va voir dehors."], func() -> void: m.jeu.aller("foret", Vector3(34, 0, -31), PI)))
