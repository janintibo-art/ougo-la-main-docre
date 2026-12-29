extends RefCounted
# Le Palais de Nacre, sous l'Ile Blanche. Une pierre qui pousse vers le haut, un crabe tetu, deux mains a la fois, puis la Baleine Pale.
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Le Palais de Nacre", "taille": 120.0, "pas": 0.5, "base": 10.0, "houle": 1.4, "eau": -0.45, "lagon": true, "depart": Vector3(0, 0, 50), "sec": Vector3(0, 0.5, 49), "musique": "nacre", "musique_fin": "archipel_fin", "bord": 999.0, "sombre": true, "plafond": 11.0, "palette": "nacre", "eau_claire": 0.52, "buts": [["na_haut", "perle", "#ff9fc0"], ["na_crabe", "perle", "#ff7f6e"], ["na_deux", "perle", "#ffd34f"]],
	"abri": ["baleine", V.call(34, 22), 19.0, "archipel", Vector3(3.4, 0.6, 12.6)], "reprises": [["na_haut", Vector3(0, 0.5, 4)], ["na_crabe", Vector3(14, 0.5, -33)], ["na_deux", Vector3(32, 0.5, -6)]],
	"formes": [
		["fosse", V.call(0, 4), 4.0, 0.5], ["fosse", V.call(14, -33), 4.0, 0.5], ["fosse", V.call(32, -6), 4.0, 0.5],
		["fosse", V.call(0, 50), 5.6, 0.5], ["rampe", V.call(0, 47), 0.5, V.call(0, 37), -4.6, 2.4], ["aire", V.call(0, 28), V.call(9, 9), -4.6], ["couloir", V.call(0, 22), V.call(0, 13), 2.0, -4.6], ["rampe", V.call(0, 14), -4.6, V.call(0, 6), 0.5, 2.2],
		["rampe", V.call(0, 2), 0.5, V.call(0, -6), -4.6, 2.2], ["aire", V.call(0, -10), V.call(6, 4), -4.6], ["couloir", V.call(0, -12), V.call(0, -33), 2.3, -4.6], ["aire", V.call(0.6, -33), V.call(3.4, 3), -4.6], ["rampe", V.call(3, -33), -4.6, V.call(11, -33), 0.5, 2.2],
		["rampe", V.call(16, -33), 0.5, V.call(24, -33), -4.6, 2.2], ["aire", V.call(33, -33), V.call(9.5, 9), -4.6], ["couloir", V.call(32, -26), V.call(32, -15), 2.0, -4.6], ["rampe", V.call(32, -16), -4.6, V.call(32, -8), 0.5, 2.2],
		["fosse", V.call(34, 22), 17.5, -6.5], ["rampe", V.call(22.6, 13.6), -6.5, V.call(33, 8.4), 0.5, 1.9], ["couloir", V.call(33, -4), V.call(34, 14.6), 1.8, 0.5],
		["chemin", [V.call(0, 51), V.call(0, 36)], 1.3], ["chemin", [V.call(0, 22), V.call(0, -12)], 1.2], ["chemin", [V.call(3, -33), V.call(24, -33)], 1.2], ["chemin", [V.call(32, -24), V.call(32, -6), V.call(34, 14)], 1.2],
	],
	"decor": {"corailbranche": 26, "corailplume": 24, "corailboule": 30, "algue": 60, "etoilemer": 24, "lueurs": 60},
	"libre": [[V.call(0, 28), 4.5], [V.call(0, 21), 3.0], [V.call(0, 37), 3.0], [V.call(0, -8), 4.5], [V.call(0, -14), 3.0], [V.call(0, -20), 3.5], [V.call(0, -27), 3.5], [V.call(0, -33), 4.0], [V.call(25, -33), 3.0], [V.call(33, -38), 4.0], [V.call(26, -38), 3.0], [V.call(38, -38), 3.0], [V.call(32, -26), 4.5], [V.call(33, -31), 3.0], [V.call(34, 22), 9.0], [V.call(24, 14), 4.0]],
	"objets": [
		{"g": "passage", "id": "na_sortie", "p": V.call(0, 54.2), "a": PI, "vers": "archipel", "mains": 0, "entrer": "Ressortir du palais", "arrive": Vector3(0, -4.6, 21.6), "cap": 0.0}, {"g": "panneau", "p": V.call(3.2, 49.4), "a": -0.5, "txt": ["Bienvenue au Palais de Nacre.", "On y entre sans bruit. On y parle bas. On y respire, si possible."]},
		# 1. vers le haut
		{"g": "poussoir", "id": "na_haut", "p": V.call(0, 28)}, {"g": "bulles", "p": V.call(0, 28)}, {"g": "barriere", "p": V.call(0, 19), "l": 6.0, "cond": ["na_haut"]}, {"g": "panneau", "p": V.call(3.6, 34.4), "a": -0.5, "txt": ["Une dalle, ça s'écrase. Un bouton, ça se pousse.", "Lève la tête."]},
		# 2. le plus tetu des deux
		{"g": "flot", "pts": [V.call(0, -31), V.call(0, -12)], "l": 2.6, "v": 7.4, "bas": true, "si": "na_crabe"}, {"g": "barriere", "p": V.call(0, -17), "l": 6.0, "sous": 2.05}, {"g": "dalle", "id": "na_dalle", "fait": "na_crabe", "p": V.call(0, -27)}, {"g": "panneau", "p": V.call(4.4, -8.2), "a": -0.7, "txt": ["Trop bas pour un cavalier. Trop fort pour un piéton.", "Il faut quelqu'un de plat, de lourd et de têtu."]},
		# 3. une main en haut, un pied en bas
		{"g": "flot", "pts": [V.call(24.5, -38), V.call(41.5, -38)], "l": 2.2, "v": 0.9}, {"g": "poussoir", "id": "na_haut2", "p": V.call(34, -38), "tenue": true}, {"g": "bulles", "p": V.call(27, -38)}, {"g": "dalle", "id": "na_bas2", "p": V.call(35.6, -30)}, {"g": "barriere", "id": "na_deux", "p": V.call(32, -23), "l": 6.0, "cond": ["na_haut2", "na_bas2"], "garde": true}, {"g": "panneau", "p": V.call(27, -28.6), "a": 0.7, "txt": ["En haut et en bas. En même temps.", "Le courant est lent. Toi, tu as des jambes."]},
		{"g": "decor", "m": "arcadenacre", "p": V.call(0, 45.2), "r": 0.0}, {"g": "decor", "m": "arcadenacre", "p": V.call(0, 6.6), "r": 0.0}, {"g": "decor", "m": "arcadenacre", "p": V.call(16.8, -33), "a": PI / 2, "r": 0.0}, {"g": "decor", "m": "arcadenacre", "p": V.call(32.2, -3.0), "r": 0.0},
		{"g": "decor", "m": "perlelampe", "p": V.call(-4.0, 50), "r": 0.4, "lum": "#ffd8f0", "lum_y": 1.0}, {"g": "decor", "m": "perlelampe", "p": V.call(-7.4, 34.6), "r": 0.4, "lum": "#a8f0ff", "lum_y": 1.0, "s": 1.3}, {"g": "decor", "m": "perlelampe", "p": V.call(7.4, 21.4), "r": 0.4, "lum": "#ffd8f0", "lum_y": 1.0, "s": 1.3}, {"g": "decor", "m": "perlelampe", "p": V.call(-3.0, 4), "r": 0.4, "lum": "#ffe6a8", "lum_y": 1.0}, {"g": "decor", "m": "perlelampe", "p": V.call(-5.0, -10.6), "r": 0.4, "lum": "#a8f0ff", "lum_y": 1.0, "s": 1.3}, {"g": "decor", "m": "perlelampe", "p": V.call(-1.8, -34.6), "r": 0.4, "lum": "#ffd8f0", "lum_y": 1.0, "s": 1.2},
		{"g": "decor", "m": "perlelampe", "p": V.call(14, -36), "r": 0.4, "lum": "#ffe6a8", "lum_y": 1.0}, {"g": "decor", "m": "perlelampe", "p": V.call(40.6, -26), "r": 0.4, "lum": "#a8f0ff", "lum_y": 1.0, "s": 1.3}, {"g": "decor", "m": "perlelampe", "p": V.call(25.4, -40), "r": 0.4, "lum": "#ffd8f0", "lum_y": 1.0, "s": 1.3}, {"g": "decor", "m": "perlelampe", "p": V.call(34.8, -6), "r": 0.4, "lum": "#ffe6a8", "lum_y": 1.0}, {"g": "decor", "m": "perlelampe", "p": V.call(45, 12), "r": 0.4, "lum": "#a8f0ff", "lum_y": 1.4, "s": 1.8}, {"g": "decor", "m": "perlelampe", "p": V.call(24, 32), "r": 0.4, "lum": "#ffd8f0", "lum_y": 1.4, "s": 1.8},
		{"g": "ambre", "p": V.call(6.8, 27)}, {"g": "ambre", "p": V.call(-3.8, -6.6)}, {"g": "ambre", "p": V.call(40.4, -40)}, {"g": "ambre", "p": V.call(46, 30)},
		{"g": "boss", "id": "baleine", "p": V.call(34, 24)},
	]}
static func objectif(m: Monde) -> String:
	var p: Vector3 = m.heros.global_position
	if Etat.fait("baleine"): return "Ressors du palais"
	if Vector2(p.x - 34, p.z - 22).length() < 19.0 and p.z > 2.0 and m.boss: return m.boss.conseil()
	if not Etat.fait("na_haut"): return "Pousse le bouton de nacre, sous le plafond"
	if not Etat.fait("na_crabe"): return "Fais peser quelqu'un de têtu sur la dalle"
	if not Etat.fait("na_deux"): return "Une pierre en haut, toi en bas, en même temps"
	return "Rejoins le cœur du palais"
static func gardien_soigne(m: Monde) -> void:
	m.plus_tard(3.4, func() -> void: m.hud.parler("La Baleine", ["Aaaaaaah.", "Mille ans que je retenais ça.", "Je croyais que si je soufflais, tout partirait avec. Et tout est resté. Même toi."], func() -> void: m.jeu.aller("archipel", Vector3(3.4, 0.6, 12.6), -1.4)))
static func parler(_m: Monde, _x: Mecanisme) -> Array: return []
