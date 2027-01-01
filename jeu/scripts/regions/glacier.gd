extends RefCounted
# Le Grand Sommeil : la salle au virage, la descente en traineau, la dalle de la chouette, puis le lac du Mammouth Endormi.
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Le Grand Sommeil", "taille": 120.0, "pas": 0.5, "base": 19.0, "houle": 1.5, "eau": -0.45, "depart": Vector3(0, 0, 48), "musique": "glacier", "musique_fin": "toundra", "bord": 999.0, "sombre": true, "plafond": 18.0, "palette": "glacier",
	"abri": ["mammouth", V.call(-8, -34), 19.0, "toundra", Vector3(14, 0, -56)], "reprises": [["porte_g1", Vector3(15, 0, 20)], ["mur_neige_g", Vector3(36, 0, -29)], ["porte_g3", Vector3(20.5, 0, -34)]],
	"buts": [["cristal_v", "cristal", "#4dffa0"], ["cristal_r", "cristal", "#ff72c4"], ["cristal_b", "cristal", "#5ab4ff"]],
	"formes": [
		["fosse", V.call(0, 46), 7.5, 0.0], ["couloir", V.call(0, 46), V.call(0, 28), 1.9, 0.0],
		# 1. la salle au virage : la cloche est au fond d'un canal, a l'ouest
		["fosse", V.call(0, 20), 10.0, 0.0], ["glace", V.call(0, 20), 8.6, 0.0], ["couloir", V.call(-4.4, 20), V.call(-17, 20), 1.6, -2.8], ["fosse", V.call(-17.0, 20), 1.1, 0.0],
		# 2. la montee, la piste, le saut
		["couloir", V.call(8, 20), V.call(17, 20), 1.9, 0.0], ["fosse", V.call(36, 33), 4.6, 9.0], ["rampe", V.call(17, 20), 0.0, V.call(35, 33), 9.0, 2.0], ["piste", [Vector3(36, 9.0, 30), Vector3(36, 2.4, 7), Vector3(36, 4.4, -0.5)], 3.0], ["piste", [Vector3(36, 2.6, -7), Vector3(36, 0, -21), Vector3(36, 0, -30)], 3.0], ["couloir", V.call(34.6, -3.5), V.call(37.4, -3.5), 3.1, -3.4],
		["gel", [V.call(36, 27), V.call(36, 9)], 1.7],
		# 3. la dalle de la chouette
		["fosse", V.call(36, -34), 8.6, 0.0], ["couloir", V.call(36, -41.5), V.call(36, -44.2), 2.6, 3.7], ["couloir", V.call(28, -34), V.call(8, -34), 2.0, 0.0],
		# 4. le lac du Mammouth
		["fosse", V.call(-8, -34), 17.5, 0.0], ["glace", V.call(-8, -34), 15.6, 0.0],
		["chemin", [V.call(0, 50), V.call(0, 28)], 1.4], ["chemin", [V.call(8, 20), V.call(17, 20), V.call(35, 33)], 1.1], ["chemin", [V.call(36, -26), V.call(36, -34), V.call(12, -34)], 1.2], ["place", V.call(36, -34), 4.0],
	],
	"decor": {"pic": 40, "perceneige": 60, "lueurs": 90, "rocneige": 6},
	"libre": [[V.call(0, 51.2), 3.0], [V.call(0, 47), 4.0], [V.call(0, 36), 3.0], [V.call(0, 20), 9.0], [V.call(12, 20), 4.0], [V.call(26, 26.5), 6.0], [V.call(36, 33), 4.0], [V.call(36, 20), 5.0], [V.call(36, 8), 6.0], [V.call(36, -14), 8.0], [V.call(36, -25), 4.0], [V.call(36, -34), 7.0], [V.call(36, -43), 4.0], [V.call(20, -34), 7.0], [V.call(-8, -34), 16.4]],
	"objets": [
		{"g": "passage", "id": "sortie_g", "p": V.call(0, 51.5), "a": PI, "vers": "toundra", "mains": 0, "entrer": "Ressortir du glacier", "arrive": Vector3(14, 0, -56), "cap": 0.0},
		{"g": "panneau", "p": V.call(3.4, 43.6), "a": -0.5, "txt": ["Chut… Ici dort le grand Mammouth. Enfin, il dort debout, et il marche.", "« Ses pieds sont larges et la glace est lisse. Ce qui glisse fait glisser. »"]}, {"g": "ambre", "p": V.call(-5, 47)},
		{"g": "virage", "p": V.call(-0.5, 20), "h": 0.0, "a": -PI / 2, "tour": 1, "fini": "cloche_g"}, {"g": "fine", "p": V.call(-9.4, 20), "h": 0.0, "t": V.call(15.2, 4.4)}, {"g": "cloche", "id": "cloche_g", "p": V.call(-17.0, 20), "h": 0.0, "ton": 0.7, "dit": "La cloche a sonné. À l'est, quelque chose s'ouvre."}, {"g": "porte", "id": "porte_g1", "cond": ["cloche_g"], "p": V.call(11.6, 20), "a": PI / 2}, {"g": "ambre", "p": V.call(6, 26)},
		{"g": "panneau", "p": V.call(33.2, 34.6), "a": 0.9, "txt": ["Une piste, un trou, un mur de neige.", "Peins le traîneau bien en face de la pente, et ne freine pas."]}, {"g": "ambre", "p": V.call(39, 35)}, {"g": "congere", "id": "mur_neige_g", "p": V.call(36, -23.6), "h": 0.0, "a": PI},
		{"g": "passage", "id": "retour_g", "p": V.call(31.5, -38.5), "h": 0.0, "a": PI / 4, "s": 0.8, "arc": true, "vers": "glacier", "mains": 0, "entrer": "Revenir au début du glacier", "arrive": Vector3(0, 0, 48)},   # la piste ne se remonte pas, et on peut arriver ici sans la chouette
		{"g": "dalle", "id": "dg", "p": V.call(36, -45.0)}, {"g": "rideau", "p": V.call(36, -39.2), "h": 3.7, "l": 5.2}, {"g": "porte", "id": "porte_g3", "cond": ["dg"], "p": V.call(24.6, -34), "a": PI / 2}, {"g": "panneau", "p": V.call(42.4, -37.6), "a": -0.9, "txt": ["La dalle est là-haut, sur le balcon. Elle attend du poids.", "Un rideau de vent la garde : il repousse Ougo, pas les pierres. Pose une pierre, peins la chouette au-dessus, face au balcon.", "Il te manque quelque chose ? La porte, à gauche du balcon, ramène au début du glacier."]}, {"g": "oeuf", "id": "oeuf_glacier", "don": "ambres", "p": V.call(42.6, -31.0), "a": -1.2, "cond": ["dg"]},
		{"g": "decor", "m": "pilier", "p": V.call(-5.6, 49), "r": 0.6, "lum": "#8fe0ff"}, {"g": "decor", "m": "pilier", "p": V.call(6.4, 14.0), "r": 0.6, "lum": "#ffb8e0"}, {"g": "decor", "m": "pilier", "p": V.call(-5.6, 27.6), "r": 0.6, "lum": "#8fe0ff"}, {"g": "decor", "m": "pilier", "p": V.call(39.4, 30.6), "h": 9.0, "r": 0.5, "lum": "#ffe2a8"}, {"g": "decor", "m": "pilier", "p": V.call(30.0, -29.6), "r": 0.6, "lum": "#9fffd0"}, {"g": "decor", "m": "pilier", "p": V.call(42.0, -27.6), "r": 0.6, "lum": "#8fe0ff"},
		{"g": "decor", "m": "pilier", "p": V.call(-8, -18.6), "r": 0.6, "s": 1.5, "lum": "#9fffd0"}, {"g": "decor", "m": "pilier", "p": V.call(-22.6, -40.4), "r": 0.6, "s": 1.5, "lum": "#ffb8e0"}, {"g": "decor", "m": "pilier", "p": V.call(2.6, -46.8), "r": 0.6, "s": 1.5, "lum": "#8fe0ff"},
		{"g": "panneau", "p": V.call(12.4, -33.6), "a": 1.2, "txt": ["Quand il gonfle ses joues, mets une pierre entre lui et toi.", "Quand il marche, pousse un glaçon dans ses gros pieds."]},
		{"g": "boss", "id": "mammouth", "p": V.call(-8, -34)},
	]}

static func objectif(m: Monde) -> String:
	var p: Vector3 = m.heros.global_position
	if Etat.fait("mammouth"): return "Ressors du glacier"
	if p.x < 11 and p.z < 0: return "Lance un glaçon dans les pieds du Mammouth, puis pose ta main"
	if p.x < 11: return "Fais sonner la cloche au fond du canal" if not m.est_actif("porte_g1") else "Suis le couloir de l'est"
	if p.z > -23: return "Descends la piste en traîneau"
	if not m.est_actif("porte_g3") and not Etat.connus.has("chouette"): return "Il te manque une empreinte : quelqu'un hulule derrière un mur de glace, au col des Souffles"
	return "Pèse sur la dalle du balcon" if not m.est_actif("porte_g3") else "Avance vers le lac du Mammouth"

static func gardien_soigne(m: Monde) -> void:
	m.hud.gain("Le Mammouth a retrouvé ses couleurs !", "Il ouvre un œil, bâille, et sourit à Ougo.")
	m.plus_tard(5.0, func() -> void: m.hud.parler("Ougo", ["Chhh… Tout va bien, gros dormeur. C'était un mauvais rêve tout blanc.", "Viens voir dehors : on t'a rallumé ta veilleuse. Elle prend tout le ciel !"], func() -> void: m.jeu.aller("toundra", Vector3(14, 0, -56), 0.0)))
