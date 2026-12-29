extends RefCounted
# Sous l'Aile d'Auvent : le vieux nid d'ecole. Un boudeur qui voyage, deux souffles, un seul souffle pour tout, puis le Vieux Ptero.
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Sous l'Aile d'Auvent", "taille": 120.0, "pas": 0.5, "base": 19.0, "houle": 1.5, "eau": -8.0, "voiles": true, "nues": true, "sel": true, "sel_dit": "Le duvet a fait glisser la peinture !", "voile_dit": "La herse arrête la main d'Ougo.", "depart": Vector3(0, 0, 48), "musique": "nid", "musique_fin": "falaises_fin", "bord": 999.0, "sombre": true, "plafond": 18.0, "palette": "nid",
	"refus": [{"p": V.call(0, 22), "t": V.call(16.4, 24.4), "bas": -1.0, "txt": "Du duvet partout ! La peinture glisse."}],
	"abri": ["auvent", V.call(22, -42), 17.0, "falaises", Vector3(54, 13.5, -45)], "reprises": [["fa_porte_g1", Vector3(0, 0, 5)], ["fa_herse_g2", Vector3(-14, 0, -27)], ["fa_bouchon", Vector3(-42, 11, -31)]],
	"buts": [["fa_vent_m", "plume", "#ff6f61"], ["fa_vent_d", "plume", "#ffd93b"], ["fa_vent_s", "plume", "#35c9c0"]],
	"formes": [
		["fosse", V.call(0, 46), 6.5, 0.0], ["couloir", V.call(0, 46), V.call(0, 32), 1.9, 0.0], ["aire", V.call(0, 22), V.call(8, 12), 0.0], ["couloir", V.call(0, 12), V.call(0, -2), 1.9, 0.0],
		["aire", V.call(0, -18), V.call(4, 6), -11.0], ["aire", V.call(0, -6), V.call(8, 7), 0.0], ["aire", V.call(0, -27), V.call(5, 4), 0.0], ["couloir", V.call(-3, -27), V.call(-20, -27), 1.9, 0.0],
		["aire", V.call(-31, -27), V.call(7.4, 9), -11.0], ["aire", V.call(-22, -27), V.call(3, 5), 0.0], ["fosse", V.call(-31, -27), 1.4, 0.0], ["aire", V.call(-42, -27), V.call(4, 4), 11.0],
		["couloir", V.call(-42, -29), V.call(-42, -37), 1.9, 11.0], ["rampe", V.call(-42, -37), 11.0, V.call(-22, -49), 5.0, 2.0], ["couloir", V.call(-22, -49), V.call(8, -44), 2.0, 5.0],
		["fosse", V.call(22, -42), 15.5, 5.0], ["fosse", V.call(32, -42), 7.5, -11.0], ["couloir", V.call(22, -42), V.call(30, -42), 1.5, 5.0], ["fosse", V.call(14, -51), 2.6, 10.0],
		["chemin", [V.call(0, 50), V.call(0, 34)], 1.3], ["chemin", [V.call(0, 11), V.call(0, -4)], 1.1], ["chemin", [V.call(0, -26), V.call(-20, -27)], 1.1], ["chemin", [V.call(-42, -28), V.call(-42, -37), V.call(-22, -49), V.call(8, -44), V.call(28, -42)], 1.2],
	],
	"decor": {"cristalplume": 14, "paillenid": 26, "touffeplume": 26, "pissenlit": 40, "lueurs": 60},
	"libre": [[V.call(0, 51.2), 3.0], [V.call(0, 47), 4.0], [V.call(0, 36), 4.0], [V.call(0, 28), 7.0], [V.call(0, 18), 8.0], [V.call(0, 9), 4.0], [V.call(0, 3), 4.0], [V.call(-2, -6), 7.0], [V.call(0, -27), 5.0], [V.call(-12, -27), 6.0], [V.call(-22, -27), 5.0], [V.call(-42, -27), 5.0], [V.call(-42, -36), 4.0], [V.call(-32, -43), 7.0], [V.call(-16, -48), 6.0], [V.call(-4, -46), 6.0], [V.call(4, -45), 5.0], [V.call(22, -42), 13.0], [V.call(14, -51), 6.0]],
	"objets": [
		{"g": "nuees", "n": 0, "lim": 40.0},
		{"g": "passage", "id": "fa_sortie_nid", "p": V.call(0, 51.5), "a": PI, "vers": "falaises", "mains": 0, "entrer": "Ressortir du nid", "arrive": Vector3(54, 13.5, -45), "cap": 0.0}, {"g": "panneau", "p": V.call(3.4, 44.2), "a": -0.5, "txt": ["Ici, on apprenait à sauter.", "Leçon un : avoir peur. Leçon deux : y aller quand même. Leçon trois : il est dessous."]},
		# 1. le boudeur voyageur
		{"g": "sel", "p": V.call(0, 22), "t": V.call(16, 24), "duvet": true}, {"g": "courant", "p": V.call(-6.4, 18), "a": PI / 2, "l": 13.0}, {"g": "moulinet", "id": "fa_moulin_g1", "p": V.call(2.6, 18), "y": 4.4, "temps": 3.0, "a": 0.0, "pied": true, "perles": Vector3(0, 3.4, 9.4)}, {"g": "porte", "id": "fa_porte_g1", "p": V.call(0, 9), "cond": ["fa_moulin_g1"]}, {"g": "galet", "p": V.call(4.6, 29), "a": -0.6}, {"g": "panneau", "p": V.call(-2.8, 32.6), "a": 0.3, "txt": ["Il veut bien voyager. Il ne veut pas marcher.", "Emmène-le comme un ballon. Et quand il est bien placé, lâche tout."]}, {"g": "fresque", "img": "fresque_nid1", "p": V.call(4.7, 33.9), "h": 1.9, "a": PI, "l": 4.6}, {"g": "ambre", "p": V.call(-6, 30)},
		# 2. deux souffles
		{"g": "hersevent", "id": "fa_herse_g2", "p": V.call(0, -18), "h": -8.0, "l": 9.0, "haut": 26.0, "cond": ["fa_moulin_g2"], "tenue": true}, {"g": "moulinet", "id": "fa_moulin_g2", "p": V.call(-6.2, -6), "y": 4.4, "tenue": true, "a": PI / 2, "perles": Vector3(-3.4, 5.0, -17.4)}, {"g": "panneau", "p": V.call(4.4, -0.6), "a": -0.3, "txt": ["Un pour la porte.", "Un pour la route."]}, {"g": "fresque", "img": "fresque_nid2", "p": V.call(-7.9, -10.4), "h": 1.9, "a": PI / 2, "l": 4.6},
		# 3. un seul souffle pour tout
		{"g": "galet", "p": V.call(-31, -27), "a": PI / 2, "bouchon": "fa_bouchon"}, {"g": "courant", "p": V.call(-31, -27), "a": -PI / 2, "colonne": 1.6, "haut": 12.0, "pen": 9.0, "c": "#ffd76a", "cond": ["fa_bouchon"]}, {"g": "hersevent", "id": "fa_herse_g3", "p": V.call(-39.4, -27), "a": PI / 2, "h": 11.0, "l": 8.6, "haut": 8.0, "cond": ["fa_bouchon"]}, {"g": "panneau", "p": V.call(-20, -23.4), "a": 0.5, "txt": ["Il est trop loin pour ta main.", "Le vent, lui, a le bras long."]}, {"g": "fresque", "img": "fresque_nid3", "p": V.call(-45.9, -27), "h": 12.9, "a": PI / 2, "l": 4.6}, {"g": "ambre", "p": V.call(-23, -47)}, {"g": "panneau", "p": V.call(-4, -44.0), "a": 0.0, "txt": ["Doucement. Il n'est pas méchant.", "Il compte. Il recompte. Il en manque toujours un."]},
		{"g": "decor", "m": "cristalplume", "p": V.call(-3.8, 49), "r": 0.5, "lum": "#ffb0c4"}, {"g": "decor", "m": "cristalplume", "p": V.call(6.8, 12), "r": 0.5, "lum": "#ffd08a"}, {"g": "decor", "m": "cristalplume", "p": V.call(-7, 32.4), "r": 0.5, "lum": "#ffb0c4"}, {"g": "decor", "m": "cristalplume", "p": V.call(6.6, -2.0), "r": 0.5, "lum": "#ffd08a"}, {"g": "decor", "m": "cristalplume", "p": V.call(4.2, -29.8), "r": 0.5, "lum": "#ffb0c4"}, {"g": "decor", "m": "cristalplume", "p": V.call(-20, -31), "r": 0.5, "lum": "#ffd08a"}, {"g": "decor", "m": "cristalplume", "p": V.call(-45.2, -30.2), "r": 0.5, "lum": "#ffb0c4"},
		{"g": "decor", "m": "cristalplume", "p": V.call(21, -28.2), "r": 0.5, "s": 1.4, "lum": "#ffb0c4"}, {"g": "decor", "m": "cristalplume", "p": V.call(9.0, -36.4), "r": 0.5, "s": 1.3, "lum": "#ffd08a"}, {"g": "decor", "m": "cristalplume", "p": V.call(21, -56.0), "r": 0.5, "s": 1.4, "lum": "#ffd08a"}, {"g": "decor", "m": "nidpetit", "p": V.call(18, -29.6), "a": 0.4, "r": 0.0}, {"g": "decor", "m": "nidpetit", "p": V.call(24.4, -29.4), "a": 1.4, "r": 0.0, "s": 0.8},
		{"g": "boss", "id": "auvent", "p": V.call(22, -42)},
	]}

static func objectif(m: Monde) -> String:
	var p: Vector3 = m.heros.global_position
	if Etat.fait("auvent"): return "Ressors du vieux nid"
	if Vector2(p.x - 22, p.z + 42).length() < 17.0 and m.boss: return m.boss.conseil()
	if not Etat.fait("fa_porte_g1"): return "Fais voyager le boudeur jusque dans le vent"
	if not Etat.fait("fa_herse_g2"): return "Lève la herse, et traverse"
	if not Etat.fait("fa_bouchon"): return "Rends léger le caillou qui bouche le vieux vent"
	return "Rejoins le Vieux Ptéro"

static func gardien_soigne(m: Monde) -> void:
	m.plus_tard(3.0, func() -> void: m.hud.parler("Auvent", ["Il n'est pas tombé, alors ?", "…", "Mille et un printemps que je vous dis de sauter. Et c'est moi qui avais peur."], func() -> void: m.jeu.aller("falaises", Vector3(54, 13.5, -42), PI)))
static func parler(_m: Monde, _x: Mecanisme) -> Array: return []
