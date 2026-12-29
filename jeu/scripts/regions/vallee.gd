extends RefCounted
# Region 1 : la Vallee des Fougeres. x vers l'est, y (Vector2) vers le sud, en metres.
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Vallée des Fougères", "taille": 160.0, "pas": 0.5, "eau": -0.45, "depart": Vector3(0, 0, 63), "musique": "vallee", "bord": 73.0,
	"blancs": [[Vector2(10, -62), 23.0, "auroch"], [Vector2(-71, -21), 12.0, "auroch"], [Vector2(71, -24), 12.0, "salamandre"]],
	"carte": {"mots": [[Vector2(0, 17), "Village"], [Vector2(10, -70), "Grotte"], [Vector2(38, -30), "Griffouilles"], [Vector2(26, -52), "Cercle de feu"], [Vector2(-67, -22), "Marais"], [Vector2(67, -25), "Forêt"], [Vector2(-36, -69), "Toundra"], [Vector2(40, 67), "Volcan"], [Vector2(67, 53), "Désert"], [Vector2(-66, 61), "Falaises"], [Vector2(-36, 74), "Archipel"], [Vector2(40, -69), "Plateau"], [Vector2(24, -66), "Le Blanc"]], "buts": [["main_rouge", Vector2(57, 30), "#ff4b2b"], ["main_bleue", Vector2(-57, 13), "#2fb4ff"], ["main_jaune", Vector2(-13, -50), "#ffc928"]]},
	"formes": [
		# nid de depart, sur sa butte
		["plateau", V.call(0, 60), 17.0, 2.1], ["fosse", V.call(0, 62), 6.0, 0.0], ["rampe", V.call(2, 46), 2.1, V.call(2, 35), 0.0, 3.0],
		# massifs de l'ouest et de l'est, avec leurs alcoves
		["boite", V.call(-61, 22), V.call(16, 24), 7.8], ["boite", V.call(61, 20), V.call(16, 26), 7.8],
		["couloir", V.call(-40, 32), V.call(-52, 32), 1.7, 0.0], ["fosse", V.call(-56, 32), 5.0, 0.0],
		["couloir", V.call(-40, 13), V.call(-52, 13), 1.8, 0.0], ["fosse", V.call(-56, 13), 5.0, 0.0],
		["couloir", V.call(40, 30), V.call(52, 30), 1.8, 0.0], ["fosse", V.call(56, 30), 5.0, 0.0],
		["couloir", V.call(40, 10), V.call(52, 10), 1.8, 0.0], ["fosse", V.call(56, 10), 5.0, 0.0],
		# nord-ouest : haut plateau et aiguille pour planer
		["plateau", V.call(-46, -34), 14.0, 4.0], ["plateau", V.call(-38, -38), 5.0, 8.2], ["rampe", V.call(-51, -41), 4.0, V.call(-41, -39.5), 8.2, 1.7],
		["lac", V.call(-13, -50), 14.5, -2.8], ["fosse", V.call(-13, -50), 4.6, 4.6],
		# nord-est : camp des Griffouilles et colonne de la libellule
		["plateau", V.call(60, -56), 6.0, 9.0], ["plateau", V.call(38, -30), 15.0, 1.0],
		# falaise du nord, ou s'ouvre la grotte
		["boite", V.call(12, -80), V.call(34, 8), 7.0], ["couloir", V.call(10, -62), V.call(10, -72.5), 2.6, 0.0],
		# porte de l'ouest, vers le marais
		["boite", V.call(-77, -21), V.call(6.5, 9), 6.5], ["couloir", V.call(-62, -21), V.call(-69.4, -21), 2.6, 0.0],
		# porte de l'est, vers la foret
		["boite", V.call(77, -24), V.call(6.5, 9), 6.5], ["couloir", V.call(62, -24), V.call(69.4, -24), 2.6, 0.0], ["chemin", [V.call(46, -27), V.call(56, -24), V.call(70, -24)], 1.2],
		# porte du nord-ouest, vers la toundra
		["boite", V.call(-36, -77), V.call(9, 6.5), 6.5], ["couloir", V.call(-36, -62), V.call(-36, -69.4), 2.6, 0.0], ["chemin", [V.call(-14, -28), V.call(-27, -32), V.call(-29.6, -46), V.call(-35, -60), V.call(-36, -70)], 1.2],
		# porte du sud-est, vers le volcan
		["boite", V.call(40, 77), V.call(9, 6.5), 6.5], ["couloir", V.call(40, 62), V.call(40, 69.4), 2.6, 0.0], ["chemin", [V.call(22, 24), V.call(29, 40), V.call(36, 54), V.call(40, 62), V.call(40, 70)], 1.2],
		# porte du sud-ouest, vers l'archipel
		["boite", V.call(-36, 77), V.call(9, 6.5), 6.5], ["couloir", V.call(-36, 62), V.call(-36, 69.4), 2.6, 0.0], ["chemin", [V.call(-30, 40), V.call(-35, 54), V.call(-36, 62), V.call(-36, 70)], 1.2],
		# porte du nord-est, vers le plateau
		["boite", V.call(40, -77), V.call(9, 6.5), 6.5], ["couloir", V.call(40, -62), V.call(40, -69.4), 2.6, 0.0], ["chemin", [V.call(38, -30), V.call(40, -46), V.call(40, -58), V.call(40, -70)], 1.2],
		# porte du nord, vers le Coeur du Blanc
		["couloir", V.call(24, -60), V.call(24, -72.5), 2.6, 0.0], ["chemin", [V.call(10, -58), V.call(18, -60), V.call(24, -64), V.call(24, -71)], 1.2],
		# porte de l'est, au sud, vers le desert
		["boite", V.call(77, 57), V.call(6.5, 9), 6.5], ["couloir", V.call(62, 57), V.call(69.4, 57), 2.6, 0.0], ["chemin", [V.call(36, 54), V.call(50, 57), V.call(62, 57), V.call(70, 57)], 1.2],
		# porte de l'ouest, au sud, vers les falaises
		["boite", V.call(-77, 57), V.call(6.5, 9), 6.5], ["couloir", V.call(-62, 57), V.call(-69.4, 57), 2.6, 0.0], ["chemin", [V.call(-20, 24), V.call(-30, 40), V.call(-46, 54), V.call(-62, 57), V.call(-70, 57)], 1.2],
		["riviere", [V.call(-82, -6), V.call(-52, -12), V.call(-26, -5), V.call(0, -9), V.call(26, -3), V.call(54, -11), V.call(82, -8)], 4.4, -2.8],
		["chemin", [V.call(2, 45), V.call(2, 34), V.call(0, 18), V.call(-2, 2), V.call(-2, -2)], 1.5], ["place", V.call(0, 17), 8.0],
		["chemin", [V.call(0, 18), V.call(-20, 24), V.call(-46, 32)], 1.2], ["chemin", [V.call(-20, 24), V.call(-30, 14), V.call(-46, 13)], 1.2],
		["chemin", [V.call(0, 18), V.call(22, 24), V.call(48, 30)], 1.2], ["chemin", [V.call(22, 24), V.call(30, 12), V.call(48, 10)], 1.2],
		["chemin", [V.call(-2, -14), V.call(6, -30), V.call(10, -50), V.call(10, -72)], 1.5], ["chemin", [V.call(6, -30), V.call(24, -30), V.call(38, -30)], 1.2], ["chemin", [V.call(6, -30), V.call(-14, -28), V.call(-32, -27)], 1.2], ["chemin", [V.call(-14, -28), V.call(-27, -19), V.call(-50, -18.6), V.call(-70, -21)], 1.2],
		["place", V.call(26, -52), 5.5], ["place", V.call(38, -30), 7.0],
	],
	"decor": {"arbre_boule": 62, "arbre_dragon": 44, "fougere": 330, "rocher": 60, "champignon": 80, "fleur": 420, "herbe": 9000, "nenuphar": 55, "cotes": 0, "menhir": 9},
	# rayon sans decor autour de chaque point
	"libre": [[V.call(0, 62), 5.0], [V.call(0, 17), 9.5], [V.call(38, -30), 8.0], [V.call(26, -52), 6.5], [V.call(-13, -50), 5.0], [V.call(60, -56), 5.0], [V.call(-38, -38), 6.0], [V.call(38, 30), 7.0], [V.call(-38, 32), 5.0], [V.call(-38, 13), 5.0], [V.call(38, 10), 5.0], [V.call(-56, 32), 3.0], [V.call(46, -46), 6.0], [V.call(-30, -27), 4.5], [V.call(10, -60), 7.0], [V.call(2, 40), 5.0], [V.call(-64, 57), 6.0], [V.call(-64, -21), 6.0], [V.call(-46, -18.6), 2.5], [V.call(64, -24), 6.0], [V.call(-9.4, 18.4), 1.6], [V.call(15.4, -58.6), 2.5], [V.call(-36, -64), 6.0], [V.call(-29.6, -46), 2.5], [V.call(40, 65), 6.0], [V.call(64, 57), 6.0], [V.call(-36, 65), 6.0], [V.call(24, -66), 5.0]],
	"objets": [
		# 1. sortir du nid : memoriser le bloc et grimper
		{"g": "source", "id": "bloc", "p": V.call(2.8, 60.2), "a": 0.3}, {"g": "ambre", "p": V.call(-3, 65)},
		{"g": "panneau", "p": V.call(-3.2, 59.5), "a": 0.5, "txt": ["Le mur dit : « La main d'ocre se souvient de ce qu'elle touche. »", "Approche du bloc, touche-le, puis repeins-le où tu veux."]},
		{"g": "fresque", "img": "fresque_mains", "p": V.call(0, 55.2), "h": 1.15, "a": 0.0, "l": 3.0},
		# village
		{"g": "decor", "m": "hutte", "p": V.call(-8, 13), "a": 0.9, "r": 1.9}, {"g": "decor", "m": "hutte", "p": V.call(8.5, 14), "a": -1.0, "r": 1.9}, {"g": "decor", "m": "hutte", "p": V.call(6, 25), "a": -2.6, "r": 1.9}, {"g": "decor", "m": "totem", "p": V.call(-5, 24), "a": 2.6, "r": 0.7},
		{"g": "source", "id": "feu", "p": V.call(0, 17)}, {"g": "source", "id": "tambour", "p": V.call(-4.4, 15.4)},
		{"g": "pnj", "m": "meme", "nom": "Mémé Silex", "p": V.call(2.6, 18.6), "a": 0.4, "id": "meme"},
		{"g": "pnj", "m": "pip", "nom": "Pip", "p": V.call(4.6, 12.6), "a": -0.5, "id": "pip", "s": 0.78},
		{"g": "pnj", "m": "chasseur", "nom": "Grand Boum", "p": V.call(-3.6, -1.6), "a": 0.3, "id": "boum", "s": 1.15},
		{"g": "ambre", "p": V.call(-8, 9.2)}, {"g": "ambre", "p": V.call(8.6, 14), "h": 3.6},
		# 2. la riviere
		{"g": "source", "id": "rondin", "p": V.call(9, 0.8), "a": 1.2}, {"g": "ambre", "p": V.call(-26, -5), "h": 0.35},
		# 3. deux dalles, une porte : main rouge
		{"g": "dalle", "id": "d1", "p": V.call(37, 26)}, {"g": "dalle", "id": "d2", "p": V.call(37, 34)}, {"g": "porte", "id": "p1", "cond": ["d1", "d2"], "p": V.call(46.4, 30), "a": PI / 2},
		{"g": "oeuf", "id": "oeuf_rouge", "don": "main_rouge", "p": V.call(57, 30), "a": -PI / 2}, {"g": "fresque", "img": "fresque_soleil", "p": V.call(44, 26.3), "h": 2.6, "a": -PI / 2, "l": 2.4},
		# 4. les ronces : un pot d'ocre
		{"g": "ronces", "id": "r1", "p": V.call(46.4, 10), "a": PI / 2}, {"g": "oeuf", "id": "oeuf_ronces", "don": "ocre", "p": V.call(57, 10), "a": -PI / 2},
		# 5. le boulet a tirer avec la liane : une flamme de vie
		{"g": "boulet", "id": "b1", "p": V.call(-44.6, 32)}, {"g": "oeuf", "id": "oeuf_boulet", "don": "vie", "p": V.call(-57, 32), "a": PI / 2},
		{"g": "panneau", "p": V.call(-38.5, 28.6), "a": 1.2, "txt": ["Une spirale est gravée sur le boulet : la liane d'Ougo peut s'y accrocher.", "Lance ta liane, puis recule : le boulet te suivra."]},
		# 6. le mur fissure : main bleue
		{"g": "fissure", "id": "f1", "p": V.call(-46.6, 13), "a": PI / 2}, {"g": "oeuf", "id": "oeuf_bleu", "don": "main_bleue", "p": V.call(-57, 13), "a": PI / 2}, {"g": "fresque", "img": "fresque_mammouth", "p": V.call(-44.3, 20.5), "h": 2.8, "a": PI / 2, "l": 5.0},
		# 7. le haut plateau, le Pteroplume, puis l'ile : main jaune
		{"g": "source", "id": "ptero", "p": V.call(-38, -39)}, {"g": "ambre", "p": V.call(-50, -30)}, {"g": "ambre", "p": V.call(-27, -43), "h": 6.0},
		{"g": "oeuf", "id": "oeuf_jaune", "don": "main_jaune", "p": V.call(-13, -50), "a": -0.9},
		# 8. le camp des Griffouilles : Boulette le mammouton
		{"g": "source", "id": "raptounet", "p": V.call(18, -20), "a": 0.8}, {"g": "camp", "id": "camp", "p": V.call(38, -30), "n": 3}, {"g": "source", "id": "mammouton", "p": V.call(42, -32), "a": -1.0, "cond": "camp", "fait": "boulette"},
		{"g": "decor", "m": "cotes", "p": V.call(36, -40), "a": 1.3, "r": 0.0}, {"g": "decor", "m": "cotes", "p": V.call(-16, 38), "a": 0.4, "r": 0.0}, {"g": "camp", "id": "camp2", "p": V.call(-18, -22), "n": 1},
		# 9. la libellule geante : un pot d'ocre
		{"g": "libellule", "id": "lib", "pts": [Vector3(46, 2.6, -46), Vector3(52, 8, -44), Vector3(57, 12, -52), Vector3(60, 12, -55), Vector3(57, 12, -52), Vector3(52, 8, -44)]}, {"g": "oeuf", "id": "oeuf_lib", "don": "ocre", "p": V.call(61.5, -57.5), "a": -0.6},
		{"g": "panneau", "p": V.call(42.5, -44.5), "a": 0.5, "txt": ["La grande libellule descend juste ici, et elle t'attend. Lance-lui ta liane : des perles vertes te montrent où.", "Puis choisis « Se laisser emmener » : c'est elle qui te portera là-haut."]},
		# 10. le cercle des quatre vasques : une flamme de vie
		{"g": "brasero", "id": "v1", "p": V.call(22.5, -55.5)}, {"g": "brasero", "id": "v2", "p": V.call(29.5, -55.5)}, {"g": "brasero", "id": "v3", "p": V.call(22.5, -48.5)}, {"g": "brasero", "id": "v4", "p": V.call(29.5, -48.5)},
		{"g": "oeuf", "id": "oeuf_feux", "don": "vie", "p": V.call(26, -52), "cond": ["v1", "v2", "v3", "v4"]},
		{"g": "ambre", "p": V.call(0, 45)}, {"g": "ambre", "p": V.call(-62, 0)}, {"g": "ambre", "p": V.call(64, -28)}, {"g": "ambre", "p": V.call(-30, 48)}, {"g": "ambre", "p": V.call(30, 50)}, {"g": "ambre", "p": V.call(20, -60), "h": 0.5},
		# la grotte
		{"g": "passage", "id": "grotte", "p": V.call(10, -72.3), "vers": "grotte", "mains": 3},
		# la porte du marais, apres l'Auroch
		{"g": "passage", "id": "porte_marais", "p": V.call(-71, -21), "a": PI / 2, "vers": "marais", "mains": 0, "cond": ["auroch"], "entrer": "Aller au Marais aux Champilampes", "arrive": Vector3(62.5, 0, 8), "cap": -PI / 2, "sans": ["Le Blanc a scellé cette porte. Je sens une grande tristesse, tout au nord…", "Il faut d'abord soigner le gardien de la vallée."]},
		{"g": "panneau", "p": V.call(-63.5, -17.6), "a": 1.9, "txt": ["Derrière cette porte dort le Marais aux Champilampes.", "« Quand le gardien de la vallée retrouvera ses couleurs, la porte s'ouvrira. »"]},
		# la porte de la foret, apres la Salamandre
		{"g": "passage", "id": "porte_foret", "p": V.call(71, -24), "a": -PI / 2, "vers": "foret", "mains": 0, "cond": ["salamandre"], "entrer": "Aller à la Forêt des Arbres-Dragons", "arrive": Vector3(-66.5, 0, 14), "cap": PI / 2, "sans": ["Le Blanc tient encore cette porte. Il a l'air de guetter le marais…", "Si la gardienne du marais retrouvait ses couleurs, il lâcherait prise."]},
		{"g": "panneau", "p": V.call(63.5, -20.6), "a": -1.9, "txt": ["Derrière cette porte pousse la Forêt des Arbres-Dragons.", "« Quand le marais brillera de nouveau, la porte s'ouvrira. »"]},
		# la porte de la toundra, apres le Cerf
		{"g": "passage", "id": "porte_toundra", "p": V.call(-36, -71), "a": 0.0, "vers": "toundra", "mains": 0, "cond": ["cerf"], "entrer": "Aller à la Toundra des Mammoutons", "arrive": Vector3(0, 0, 66.5), "cap": PI, "sans": ["Brr ! Un courant d'air glacé passe sous la porte. Le Blanc la tient fermée.", "Il regarde vers la grande forêt. Si son gardien retrouvait ses couleurs…"]},
		{"g": "panneau", "p": V.call(-31.6, -63.6), "a": -0.5, "txt": ["Derrière cette porte souffle la Toundra des Mammoutons.", "« Quand la grande forêt respirera de nouveau, la porte s'ouvrira. »"]},
		# la porte du volcan, apres le Mammouth
		{"g": "passage", "id": "porte_volcan", "p": V.call(40, 71), "a": PI, "vers": "volcan", "mains": 0, "cond": ["mammouth"], "entrer": "Aller au Volcan Ronron", "arrive": Vector3(0, 0, -66.5), "cap": 0.0, "sans": ["Cette porte est tiède. Et elle vibre un peu, comme un ventre de chat.", "Le Blanc la garde fermée. Il surveille les collines gelées, au nord-ouest."]},
		{"g": "panneau", "p": V.call(44.4, 63.4), "a": 2.6, "txt": ["Derrière cette porte ronronne un volcan. Enfin, il ronronnait.", "« Quand le ciel du nord dansera de nouveau, la porte s'ouvrira. »"]},
		# la porte du desert, apres Ronron
		{"g": "passage", "id": "porte_falaises", "p": V.call(-71, 57), "a": PI / 2, "vers": "falaises", "mains": 0, "cond": ["reine"], "entrer": "Aller aux Falaises des Ptéroplumes", "arrive": Vector3(66.5, 0, 48), "cap": -PI / 2, "sans": ["Pas un bruit derrière. Pas un souffle non plus.", "C'est drôle, un silence qui a le vertige."]}, {"g": "panneau", "p": V.call(-63.5, 60.4), "a": 2.2, "txt": ["Derrière cette porte se taisent les Falaises des Ptéroplumes.", "Quand la Reine sentira de nouveau le sable, la porte s'ouvrira."]},
		{"g": "passage", "id": "porte_archipel", "p": V.call(-36, 71), "a": PI, "vers": "archipel", "mains": 0, "cond": ["auvent"], "entrer": "Aller à l'Archipel des Coquilles", "arrive": Vector3(0, 0, -68.6), "cap": 0.0, "sans": ["Ça sent le sel. Ou les pieds. Le sel, plutôt.", "On dirait que quelqu'un, là derrière, retient son souffle."]}, {"g": "panneau", "p": V.call(-32.6, 63.5), "a": -0.5, "txt": ["Derrière cette porte se baigne l'Archipel des Coquilles.", "Quand le Vieux Ptéro rendra le vent, la porte s'ouvrira."]},
		{"g": "passage", "id": "porte_desert", "p": V.call(71, 57), "a": -PI / 2, "vers": "desert", "mains": 0, "cond": ["ronron"], "entrer": "Aller au Désert des Os qui chantent", "arrive": Vector3(-66.5, 0, 0), "cap": PI / 2, "sans": ["Du sable coule sous la porte. Et on entend… non. On n'entend plus rien.", "Le Blanc la garde fermée. Il a l'air de surveiller le volcan."]},
		{"g": "panneau", "p": V.call(63.5, 60.4), "a": 2.2, "txt": ["Derrière cette porte dort le Désert des Os qui chantent.", "« Quand le gros chat ronronnera de nouveau, la porte s'ouvrira. »"]},
		{"g": "passage", "id": "porte_plateau", "p": V.call(40, -71), "a": 0.0, "vers": "plateau", "mains": 0, "cond": ["baleine"], "entrer": "Monter au Plateau des Géants", "arrive": Vector3(0, 0, 66.5), "cap": PI, "sans": ["Boum. Trois secondes. Boum.", "Quelqu'un marche derrière cette porte. Ou alors c'est le ciel."]}, {"g": "panneau", "p": V.call(43.4, -63.5), "a": -2.6, "txt": ["Derrière cette porte se dresse le Plateau des Géants.", "Quand la Baleine aura repris son souffle, la porte s'ouvrira."]},
		{"g": "passage", "id": "porte_coeur", "p": V.call(24, -72.3), "a": 0.0, "vers": "coeur", "mains": 0, "cond": ["geants"], "entrer": "Entrer dans le Cœur du Blanc", "arrive": Vector3(0, 0, 65.5), "cap": PI, "sans": ["Une porte sans poignée, sans couleur, sans rien.", "On dirait que personne n'a encore décidé ce qu'il y a derrière."]}, {"g": "panneau", "p": V.call(27.2, -65.4), "a": -0.5, "txt": ["Derrière cette porte, il n'y a pas encore d'image.", "Quand les Géants pourront s'asseoir, la porte s'ouvrira."]},
		{"g": "voyage", "id": "vallee_village", "p": V.call(-10.2, 18.6), "a": 1.4}, {"g": "voyage", "id": "vallee_nord", "p": V.call(15.8, -59.4), "a": -0.7},
	] + ([{"g": "decor", "m": "pteroperche", "p": V.call(-36.4, -40.2), "a": -0.6, "r": 0.0}] if Etat.fait("auvent") else [])}   # Virgule est venu manger

static func suite() -> String: # une terre visitee mais pas encore sauvee attend toujours
	for q in [["salamandre", "Le marais t'attend, derrière la porte de l'ouest"], ["cerf", "La forêt t'attend, derrière la porte de l'est"], ["mammouth", "La toundra t'attend, derrière la porte du nord-ouest"], ["ronron", "Le volcan t'attend, derrière la porte du sud-est"], ["reine", "Le désert t'attend, tout à l'est, derrière la porte de sable"], ["auvent", "Les falaises t'attendent, à l'ouest, au bout des prés du sud"], ["baleine", "La mer t'attend, au sud-ouest du village, derrière la porte qui sent le sel"], ["geants", "Les Géants t'attendent, au nord-est, derrière le camp des Griffouilles"], ["blanc", "Le Blanc t'attend, au nord, à droite de la grotte"]]: if not Etat.fait(q[0]): return q[1]
	return "Il reste des œufs et de l'ambre à trouver !"
static func objectif(m: Monde) -> String:
	if not Etat.connus.has("bloc"): return "Touche le bloc de pierre avec ta main d'ocre"
	if Etat.fait("auroch"): return "La vallée est sauvée. Une porte s'est ouverte à l'ouest !" if not Etat.fait("vu_marais") else ("Une porte s'est ouverte à l'est, vers la forêt !" if Etat.fait("salamandre") and not Etat.fait("vu_foret") else ("Une porte s'est ouverte au nord-ouest, vers la toundra !" if Etat.fait("cerf") and not Etat.fait("vu_toundra") else ("Une porte s'est ouverte au sud-est, vers le volcan !" if Etat.fait("mammouth") and not Etat.fait("vu_volcan") else ("Une porte s'est ouverte à l'est, au sud du village, vers le désert !" if Etat.fait("ronron") and not Etat.fait("vu_desert") else ("Une porte s'est ouverte à l'ouest, au bout des prés du sud, vers les falaises !" if Etat.fait("reine") and not Etat.fait("vu_falaises") else ("Une porte s'est ouverte au sud-ouest du village, vers l'archipel !" if Etat.fait("auvent") and not Etat.fait("vu_archipel") else ("Une porte s'est ouverte au nord-est, derrière les Griffouilles !" if Etat.fait("baleine") and not Etat.fait("vu_plateau") else ("Une porte s'est ouverte au nord, près de la grotte !" if Etat.fait("geants") and not Etat.fait("vu_coeur") else suite()))))))))
	if m.heros.global_position.z > 44 and Etat.mains() == 0 and not Etat.fait("vu_meme"): return "Peins un bloc et sors du trou"
	if not Etat.fait("vu_meme"): return "Va parler à Mémé Silex, au village"
	if not Etat.fait("liane_lancee") and Etat.connus.has("bloc") and Etat.mains() < 3 and Vector2(m.heros.global_position.x, m.heros.global_position.z - 17.0).length() < 20.0: return "Essaie ta liane : peins un bloc, puis accroche-le avec " + m.jeu.touche("liane")
	return "Trouve les trois Mains de couleur (%d sur 3)" % Etat.mains() if Etat.mains() < 3 else "Entre dans la grotte, tout au nord"

static func parler(_m: Monde, x: Mecanisme) -> Array:
	var l: Array = []
	match x.id:
		"meme":
			if Etat.fait("auroch"):
				l = ["Tu l'as fait, petit poilu ! La vallée a retrouvé ses couleurs.", "Mais au-delà des collines, tout est encore blanc. D'autres terres attendent ta main.", "Suis la rivière vers l'ouest : la vieille porte du marais s'est rouverte."]
				if Etat.fait("salamandre"): l = ["On voit briller le marais jusqu'ici, la nuit ! C'est toi qui as fait ça ?", "La porte de l'est s'est rouverte, au-delà du camp des Griffouilles. Elle mène à la grande forêt."]
				if Etat.fait("cerf"): l = ["Ça sent la sève jusque dans ma hutte ! L'Arbre-Mère s'est réveillée ?", "Et tu sens ce froid ? La porte du nord-ouest s'est rouverte, derrière le lac. Couvre-toi !"]
				if Etat.fait("mammouth"): l = ["Cette nuit, le ciel dansait au-dessus des collines. Vert, rose et bleu !", "Quatre terres sur dix, petit poilu. Et la porte du sud-est, au bout des prés, est devenue toute tiède. Va donc voir !"]
				if Etat.fait("ronron"): l = ["Le sol ronronne jusque sous mon lit ! Mes vieux os adorent ça.", "Cinq terres sur dix, petit poilu. Et la porte de l'est, au bout des prés du sud, se met à faire des ronds dans l'herbe ! Emporte à boire."]
				if Etat.fait("reine"): l = ["Six terres sur dix ! Et mes rhumatismes dansent.", "On entend chanter jusqu'ici, quand le vent vient de l'est. Grand-Père Long-Cou a toujours eu une belle voix.", "Et la porte de l'ouest, au bout des prés du sud, me décoiffe en passant ! Vas-y, petit poilu. Et ne crache pas dans le vent."]
				if Etat.fait("auvent"): l = ["Sept terres sur dix !", "Et le petit ptéro du plateau reçoit de la visite. Il a mis la table.", "La porte du sud-ouest s'est rouverte, au bout du chemin. Ça sent le sel. Si tu trouves un coquillage, ramène-le-moi : j'écouterai la mer en faisant la soupe."]
				if Etat.fait("baleine"): l = ["Huit terres sur dix !", "Tu as entendu, cette nuit ? Un grand « aaah », venu du sud. Toute la vallée a soufflé avec.", "Et depuis, ça gronde au nord-est, derrière le camp des Griffouilles. Toutes les trois secondes. J'ai compté, je ne dors plus."]
				if Etat.fait("geants"): l = ["Neuf terres sur dix !", "Il y a un nuage doré, là-haut, posé sur trois pierres. On dirait un champignon. Un très gros champignon.", "Il ne reste que le Blanc, petit poilu. Le vrai. Repose-toi un peu avant. Les Géants le font bien, eux."]
				if Etat.fait("geants"): l[2] = "Il ne reste que le Blanc, petit poilu. Le vrai. Sa porte est au nord, à droite de la grotte. Elle n'a même pas de poignée."
				if Etat.fait("blanc"): l = ["Dix terres sur dix. Et le Blanc qui dessine des soleils dans les coins !", "Tu sais, je croyais qu'il fallait le chasser. Il fallait lui tendre la main. À mon âge, j'apprends encore.", "Va te promener. Il doit bien rester un œuf ou deux que tu n'as pas trouvés."]
			elif Etat.ambres >= 8 and not Etat.fait("troc"): Etat.ambres -= 8; Etat.ocre_max += 1; Etat.faire("troc"); Sons.jouer("gagne", x.global_position); l = ["Oh, huit perles d'ambre ! Donne, donne !", "Tiens, un pot d'ocre bien rempli. Tu pourras peindre davantage."]
			elif not Etat.fait("vu_meme"): Etat.faire("vu_meme"); l = ["Ougo ! Regarde au nord : le Blanc a tout effacé autour de la grotte.", "Ta main d'ocre se souvient de ce qu'elle touche. Touche, puis repeins. C'est ça, ton pouvoir.", "Et n'oublie pas la liane que je t'ai tressée, enroulée à ta taille ! Elle accroche les choses, même celles qui volent.", "Trouve les trois Mains de couleur, cachées dans de gros œufs : à l'est, à l'ouest, et sur l'île du lac.", "Et si tu trouves huit perles d'ambre, je te ferai un beau troc."]
			elif Etat.mains() >= 3: l = ["Tu as les trois Mains ! File à la grotte, tout au nord."]
			else:
				var p: Array = [["main_rouge", "À l'est, deux dalles veulent être pesées en même temps."], ["main_bleue", "À l'ouest, un mur fissuré attend une grosse tête."], ["main_jaune", "Le Ptéroplume vit au plus haut du plateau, au nord-ouest."]].filter(func(q: Array) -> bool: return not Etat.fait(q[0]))
				l = ["Plus qu'une Main de couleur !" if Etat.mains() == 2 else "Il te manque %d Mains de couleur." % (3 - Etat.mains()), p[int(x.t) % p.size()][1]]
			if Etat.fait("auroch") and Etat.ambres >= 8 and not Etat.fait("troc"): Etat.ambres -= 8; Etat.ocre_max += 1; Etat.faire("troc"); Sons.jouer("gagne", x.global_position); l.append("Et tu as huit perles d'ambre ! Tiens, un pot d'ocre bien rempli.")
		"pip":
			if Etat.fait("boulette") and not Etat.fait("merci_pip"): Etat.faire("merci_pip"); Etat.ambres += 3; Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["Tu as sauvé Boulette ! Mon mammouton à moi !", "Il va rester jouer là-bas, il adore cet endroit. Tiens, trois perles d'ambre !"]
			elif Etat.fait("boulette"): l = ["Boulette adore foncer dans les murs. Surtout les murs fissurés !"]
			else: l = ["Mon mammouton Boulette a disparu ! Il est parti au nord-est, de l'autre côté de la rivière.", "Il y a plein de Griffouilles là-bas. Moi, je ne peux pas y aller…"]
		"boum": l = ["Moi, Grand Boum, je ne sais pas nager. Toi non plus.", "Mais un rondin, ça flotte ! Pose-en un, monte dessus, et pose le suivant."] if not Etat.connus.has("rondin") else ["Un rondin devant l'autre, et hop ! Quand tu n'as plus d'ocre, le plus vieux s'efface."]
	return l
