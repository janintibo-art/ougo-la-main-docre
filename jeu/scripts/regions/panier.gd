extends RefCounted
# Le Panier : la tortue livreuse, la tortue volante, le retardateur de glace, puis l'arbre a chat de Ronron.
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Le Panier", "taille": 120.0, "pas": 0.5, "base": 19.0, "houle": 1.5, "eau": -0.45, "lave": true, "depart": Vector3(0, 0, 48), "musique": "panier", "musique_fin": "volcan", "bord": 999.0, "sombre": true, "plafond": 18.0, "palette": "panier",
	"sans_pose": [[V.call(12.4, -14), 7.5, 2.0], [V.call(-33, -29), 6.0, -1.0]],   # la ou il y a des poils de chat
	"abri": ["ronron", V.call(3, -41.5), 17.0, "volcan", Vector3(0, 0, 59)], "reprises": [["bouchon_v1", Vector3(0, 0, 0.5)], ["porte_v2", Vector3(-15, 0, -14.5)], ["porte_v3", Vector3(-14.5, 0, -41.5)]],
	"buts": [["patte_o", "patte", "#ffb02e"], ["patte_e", "patte", "#ff6f9f"], ["patte_s", "patte", "#b06bff"]],
	"formes": [
		["fosse", V.call(0, 46), 7.5, 0.0], ["couloir", V.call(0, 46), V.call(0, 30), 1.9, 0.0],
		# 1. la livreuse : un quai, un lac, un replat derriere son voile
		["couloir", V.call(-5, 27.5), V.call(5, 27.5), 3.2, 0.0], ["fosse", V.call(0, 16.2), 8.5, -2.8], ["couloir", V.call(-2.2, 6.2), V.call(2.2, 6.2), 2.7, 0.0], ["couloir", V.call(0, 4), V.call(0, -8), 1.9, 0.0],
		# 2. la tortue volante : une rotonde, une corniche derriere sa chatiere
		["fosse", V.call(0, -14), 8.5, 0.0], ["couloir", V.call(9.8, -14), V.call(16.6, -14), 2.2, 3.6], ["couloir", V.call(-7, -14.5), V.call(-21, -14.5), 1.9, 0.0],
		# 3. le retardateur : un anneau de sol, une croute au sud-ouest, un couvercle au nord
		["fosse", V.call(-33, -16), 13.5, 0.0], ["fosse", V.call(-33, -16), 9.2, -2.8], ["couloir", V.call(-33, -31.4), V.call(-33, -41.5), 1.9, 7.0], ["rampe", V.call(-33, -41.5), 7.0, V.call(-13, -41.5), 0.0, 2.0],
		# 4. l'arbre a chat
		["fosse", V.call(3, -41.5), 15.5, 0.0], ["fosse", V.call(3, -41.5), 10.8, -2.8], ["fosse", V.call(3, -41.5), 6.3, 0.0],
		["chemin", [V.call(0, 50), V.call(0, 28)], 1.4], ["chemin", [V.call(0, 5), V.call(0, -14), V.call(-20, -14.5)], 1.1], ["place", V.call(0, -14), 4.0], ["chemin", [V.call(-33, -33), V.call(-33, -41.5), V.call(-14, -41.5)], 1.2],
	],
	"decor": {"orgue": 26, "cailloulave": 50, "fleurbraise": 60, "boulemousse": 24, "lueurs": 60},
	"libre": [[V.call(0, 51.2), 3.0], [V.call(0, 47), 4.0], [V.call(0, 36), 3.0], [V.call(0, 27.5), 5.0], [V.call(0, 5.6), 5.0], [V.call(0, -3), 4.0], [V.call(0, -14), 7.4], [V.call(12, -14), 7.0], [V.call(-14, -14.5), 7.0], [V.call(-33, -16), 14.0], [V.call(-33, -36), 6.0], [V.call(-23, -41.5), 10.0], [V.call(3, -41.5), 14.6]],
	"objets": [
		{"g": "passage", "id": "sortie_p", "p": V.call(0, 51.5), "a": PI, "vers": "volcan", "mains": 0, "entrer": "Ressortir du Panier", "arrive": Vector3(0, 0, 59), "cap": PI},
		{"g": "panneau", "p": V.call(3.4, 43.6), "a": -0.5, "txt": ["Ici dort Ronron. Enfin, il ne dort pas : il boude.", "« Un chat ne vient jamais quand on l'appelle. Il vient quand ça bouge. »"]}, {"g": "ambre", "p": V.call(-5, 47)},
		# 1
		{"g": "panneau", "p": V.call(6.2, 29.0), "a": -0.7, "txt": ["De l'autre côté : un voile, un bouchon, et pas la moindre flamme.", "Elle porte tout ce qu'on lui pose sur le dos. Et quand elle a mangé, elle a chaud. Très chaud."]}, {"g": "voile", "id": "voile_v1", "p": V.call(0, 8.0), "h": 0.0, "l": 9.6, "cond": ["bouchon_v1"]}, {"g": "pimentier", "p": V.call(2.0, 4.9)}, {"g": "bouchon", "id": "bouchon_v1", "p": V.call(0, 3.6), "a": 0.0}, {"g": "ambre", "p": V.call(-6.4, 27.5)},
		# 2
		{"g": "chatiere", "p": V.call(9.7, -14), "h": 3.6, "a": PI / 2}, {"g": "dalle", "id": "dv", "p": V.call(14.4, -14)}, {"g": "pimentier", "p": V.call(16.4, -14)}, {"g": "porte", "id": "porte_v2", "cond": ["dv"], "p": V.call(-11.8, -14.5), "a": PI / 2}, {"g": "panneau", "p": V.call(4.4, -8.4), "a": -0.5, "txt": ["La dalle est là-haut, derrière la chatière. Ougo est trop grand. Une pierre aussi.", "Une tortue, par contre… Mais une tortue, ça ne grimpe pas. À moins de la chatouiller par-dessous.", "Et ne compte pas peindre là-haut : il y a des poils de chat partout."]}, {"g": "ambre", "p": V.call(-4.0, -19.6)},
		# 3
		{"g": "bouchon", "id": "croute", "p": V.call(-39.6, -4.6), "h": 0.0, "a": 2.618, "repousse": true}, {"g": "flamme", "p": V.call(-36.9, -5.1)}, {"g": "bulle", "id": "bulle_v3", "apres": "croute", "duree": 1.0, "pts": [V.call(-39.2, -5.6), V.call(-43.2, -11.4), V.call(-44.4, -17.0), V.call(-42.2, -23.0), V.call(-37.6, -26.6), V.call(-33, -27.3)]}, {"g": "couvercle", "id": "couvercle_v", "p": V.call(-33, -27.2), "hauts": [7.0], "vif": "bulle_v3", "fini": "porte_v3"},
		{"g": "panneau", "p": V.call(-22.4, -11.6), "a": -1.2, "txt": ["La croûte casse, la bulle court, le couvercle saute. Une seule fois. Et la croûte se referme.", "Trop loin pour courir. Il faudrait que le piment attende un peu. Qu'est-ce qui le garderait au frais ?"]}, {"g": "ambre", "p": V.call(-28.6, -4.4)}, {"g": "oeuf", "id": "oeuf_panier", "don": "ambres", "p": V.call(-24.0, -23.6), "a": -0.9},
		{"g": "dalle", "id": "dv3", "p": V.call(-33, -33.6)}, {"g": "porte", "id": "porte_v3", "cond": ["dv3"], "p": V.call(-33, -36.4), "a": 0.0},
		# 4
		{"g": "panneau", "p": V.call(-10.8, -39.6), "a": 1.2, "txt": ["Attention, gros chat vexé.", "D'abord, il est gourmand. Ensuite, il veut jouer. Enfin, il se perche : c'est un chat."]},
		{"g": "decor", "m": "lampelave", "p": V.call(-3.4, 49), "r": 0.4, "lum": "#ff9a6a"}, {"g": "decor", "m": "lampelave", "p": V.call(-6.8, 29.4), "r": 0.4, "lum": "#ff9a6a"}, {"g": "decor", "m": "lampelave", "p": V.call(-3.2, 4.6), "r": 0.4, "lum": "#ffb06a"}, {"g": "decor", "m": "lampelave", "p": V.call(4.6, -20.0), "r": 0.4, "lum": "#ff9a6a"}, {"g": "decor", "m": "lampelave", "p": V.call(-22.2, -8.4), "r": 0.4, "lum": "#ff7ab0"}, {"g": "decor", "m": "lampelave", "p": V.call(-44.6, -23.4), "r": 0.4, "lum": "#ffb06a"},
		{"g": "decor", "m": "pelotedecor", "p": V.call(4.6, 49.4), "a": 0.8, "r": 0.9}, {"g": "decor", "m": "pelotedecor", "p": V.call(-5.6, -9.6), "a": 2.0, "r": 0.9}, {"g": "decor", "m": "coussinet", "p": V.call(5.4, 42.0), "a": 0.3, "r": 0.0, "b": Vector3(2.4, 0.0, 2.4)},
		{"g": "decor", "m": "lampelave", "p": V.call(3, -27.0), "r": 0.4, "s": 1.5, "lum": "#ff9a6a"}, {"g": "decor", "m": "lampelave", "p": V.call(15.6, -48.8), "r": 0.4, "s": 1.5, "lum": "#ff7ab0"}, {"g": "decor", "m": "lampelave", "p": V.call(-9.6, -48.8), "r": 0.4, "s": 1.5, "lum": "#ffb06a"},
		{"g": "decor", "m": "poils", "p": V.call(8.3, -12.9), "a": 0.4, "r": 0.0}, {"g": "decor", "m": "poils", "p": V.call(8.6, -15.2), "a": 1.9, "r": 0.0}, {"g": "decor", "m": "poils", "p": V.call(11.2, -12.6), "a": 2.6, "r": 0.0}, {"g": "decor", "m": "poils", "p": V.call(12.0, -15.4), "a": 0.9, "r": 0.0}, {"g": "decor", "m": "poils", "p": V.call(16.0, -12.7), "a": 3.4, "r": 0.0}, {"g": "decor", "m": "poils", "p": V.call(13.2, -13.2), "a": 5.0, "r": 0.0},
		{"g": "decor", "m": "poils", "p": V.call(-30.2, -28.3), "a": 0.2, "r": 0.0}, {"g": "decor", "m": "poils", "p": V.call(-35.6, -28.0), "a": 1.4, "r": 0.0}, {"g": "decor", "m": "poils", "p": V.call(-31.2, -25.4), "a": 2.2, "r": 0.0}, {"g": "decor", "m": "poils", "p": V.call(-35.0, -24.9), "a": 3.3, "r": 0.0}, {"g": "decor", "m": "poils", "p": V.call(-29.2, -25.8), "a": 4.4, "r": 0.0}, {"g": "decor", "m": "poils", "p": V.call(-37.4, -26.9), "a": 5.2, "r": 0.0}, {"g": "decor", "m": "poils", "p": V.call(-31.6, -32.0), "a": 0.7, "r": 0.0}, {"g": "decor", "m": "poils", "p": V.call(-34.5, -32.3), "a": 2.9, "r": 0.0},
		{"g": "boss", "id": "ronron", "p": V.call(3, -41.5)},
	]}

static func objectif(m: Monde) -> String:
	var p: Vector3 = m.heros.global_position
	if Etat.fait("ronron"): return "Ressors du Panier"
	if Vector2(p.x - 3, p.z + 41.5).length() < 17.0 and m.boss: return m.boss.conseil()
	if not Etat.fait("bouchon_v1"): return "Fais sauter le bouchon, de l'autre côté du lac"
	if not Etat.fait("porte_v2"): return "Pèse sur la dalle, là-haut, derrière la chatière"
	if not Etat.fait("porte_v3"): return "Casse la croûte, puis cours jusqu'au couvercle"
	return "Descends vers Ronron"

static func gardien_soigne(m: Monde) -> void:
	m.hud.gain("Ronron a retrouvé ses couleurs !", "Il pose le menton par terre, et tout le volcan ronronne.")
	m.plus_tard(5.0, func() -> void: m.hud.parler("Ougo", ["Là, là… Tu n'étais pas méchant. Tu avais froid aux pattes, c'est tout.", "Allez, gros matou. Fais chauffer les bains : au village, ils ont les orteils tout bleus !"], func() -> void: m.jeu.aller("volcan", Vector3(0, 0, 59), PI)))
