extends RefCounted
# Region 5 : le Volcan Ronron. Un volcan-matou roule en boule : sa queue de lave au nord, un village pose sur une patte, trois Pattes froides a l'ouest, a l'est et au sud, sa tete au bout.
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Volcan Ronron", "taille": 160.0, "pas": 0.5, "base": 0.0, "houle": 0.30, "eau": -0.45, "lave": true, "depart": Vector3(0, 0, -64), "musique": "volcan", "bord": 73.0, "palette": "volcan",
	"blancs": [[V.call(-66, 23), 9.0, "patte_o"], [V.call(59, 14.5), 8.0, "patte_e"], [V.call(57, 49), 9.0, "patte_s"]],
	"buts": [["patte_o", "patte", "#ffb02e"], ["patte_e", "patte", "#ff6f9f"], ["patte_s", "patte", "#b06bff"]], "buts_finis": "Les trois Pattes sont chaudes. Au sud, Ronron a ouvert les yeux !",
	"carte": {"mots": [[V.call(6, -13), "Bouillotte-les-Bains"], [V.call(0, -70), "Vallée"], [V.call(0, 68), "Le Panier"], [V.call(-37, -31), "Lac Moustache"], [V.call(-49, 8), "Canal"], [V.call(43, -25), "La Cuvette"], [V.call(56, -6), "Les Soupirs"], [V.call(46, 28), "Cheminée"], [V.call(46, 49), "Les Douves"], [V.call(-14, 37), "Étang des Marmites"], [V.call(-46, 54), "Couloir de la Bombe"], [V.call(18, 7), "Cloquettes"], [V.call(24, -49), "La Queue"]],
		"buts": [["patte_o", V.call(-67, 21), "#ffb02e"], ["patte_e", V.call(59, 14), "#ff6f9f"], ["patte_s", V.call(58, 48), "#b06bff"]]},
	"formes": [
		# la porte du nord, vers la vallee ; la queue du chat, un fleuve de lave
		["boite", V.call(0, -77), V.call(9, 6.5), 6.5], ["couloir", V.call(0, -62), V.call(0, -69.4), 2.6, 0.0], ["ravin", [V.call(-82, -50), V.call(-40, -47), V.call(0, -49), V.call(40, -46), V.call(82, -50)], 2.75, -2.8],
		# le flanc de l'ouest : le lac Moustache, l'Anse aux Piments, la crique, le canal, la premiere Patte
		["boite", V.call(-54, -3), V.call(22, 33), 12.0], ["fosse", V.call(-35.3, -20), 9.3, -2.8], ["fosse", V.call(-48.6, -20), 5.0, 0.0], ["fosse", V.call(-37.6, -9.4), 2.4, 0.0], ["couloir", V.call(-48.6, -23), V.call(-48.6, -32), 1.8, 0.0], ["couloir", V.call(-48.6, -32), V.call(-30, -33), 1.8, 0.0],
		["couloir", V.call(-33, 8), V.call(-49, 8), 3.0, -2.8], ["couloir", V.call(-49, 8), V.call(-49, 22), 3.0, -2.8], ["couloir", V.call(-49, 22), V.call(-61.4, 22), 3.0, -2.8], ["fosse", V.call(-45.0, 15), 1.9, 0.0], ["fosse", V.call(-66, 22), 4.6, 0.0], ["couloir", V.call(-66, 24), V.call(-66, 34), 2.0, 0.0],
		# le flanc de l'est : la Cuvette, la corniche, le Champ des Soupirs et sa mare, la poche de la deuxieme Patte
		["boite", V.call(54, -6.5), V.call(22, 28.5), 22.0], ["couloir", V.call(29, -24), V.call(38, -24), 2.0, 0.0], ["fosse", V.call(43, -24), 6.0, 0.0], ["couloir", V.call(51, -24), V.call(53, -18), 2.4, 5.6], ["fosse", V.call(59, -5), 12.5, 0.0], ["fosse", V.call(61.5, -9), 6.5, -2.8], ["rampe", V.call(53, -18), 5.6, V.call(49.5, -6), 0.0, 2.2], ["couloir", V.call(51.2, -12.0), V.call(53.0, -11.5), 1.1, 2.8],
		["fosse", V.call(59, 13.2), 5.2, 10.5], ["couloir", V.call(59, 9), V.call(59, 12), 1.8, 10.5],
		# les Douves et la troisieme Patte
		["boite", V.call(54, 49), V.call(17, 13), 22.0], ["couloir", V.call(37, 43), V.call(37, 55), 2.75, -2.8], ["couloir", V.call(41.05, 46.4), V.call(41.05, 51.6), 2.0, 0.0], ["couloir", V.call(42.4, 49), V.call(51, 49), 1.9, 0.0], ["fosse", V.call(56, 49), 5.0, 0.0],
		# l'etang des Marmites, le couloir de la Bombe, la tete du chat
		["fosse", V.call(-14, 38), 10.0, -2.8], ["fosse", V.call(-14, 32.5), 1.1, 0.0], ["fosse", V.call(-9.2, 40.8), 1.1, 0.0], ["fosse", V.call(-18.8, 40.8), 1.1, 0.0],
		["boite", V.call(-57, 54), V.call(18, 9), 12.0], ["couloir", V.call(-37, 54), V.call(-60, 54), 1.6, 0.0], ["fosse", V.call(-64, 54), 3.6, 0.0],
		["boite", V.call(0, 76), V.call(26, 9), 12.0], ["plateau", V.call(-13, 72), 5.0, 17.0], ["plateau", V.call(13, 72), 5.0, 17.0], ["couloir", V.call(0, 60), V.call(0, 69), 2.8, 0.0],
		# le village : une grande empreinte de patte
		["place", V.call(0, -16), 9.0], ["place", V.call(-11.5, -26), 3.6], ["place", V.call(-4.2, -31.5), 3.6], ["place", V.call(4.2, -31.5), 3.6], ["place", V.call(11.5, -26), 3.6],
		["chemin", [V.call(0, -70), V.call(0, -54)], 1.5], ["chemin", [V.call(0, -44), V.call(0, -38)], 1.4], ["chemin", [V.call(-8, -18), V.call(-24, -20)], 1.2], ["chemin", [V.call(8, -18), V.call(22, -24), V.call(31, -24)], 1.2], ["chemin", [V.call(0, -8), V.call(1, 12), V.call(4, 30), V.call(2, 46), V.call(0, 62)], 1.4], ["chemin", [V.call(0, 4), V.call(-16, 7), V.call(-28, 8)], 1.2],
		["chemin", [V.call(4, 30), V.call(24, 28), V.call(41, 31)], 1.1], ["chemin", [V.call(3, 42), V.call(18, 47), V.call(31, 49)], 1.1], ["chemin", [V.call(1, 50), V.call(-18, 54), V.call(-37, 54)], 1.1], ["place", V.call(0, 58), 5.0], ["place", V.call(46, 31), 4.0], ["place", V.call(18, 8), 4.5],
	],
	"decor": {"parasol": 90, "orgue": 34, "rocvolcan": 24, "boulemousse": 70, "cailloulave": 60, "menhir": 4, "fleurbraise": 260, "herbedoree": 2600},
	"libre": [[V.call(0, -64), 5.0], [V.call(0, -53), 7.0], [V.call(0, -42), 6.0], [V.call(0, -20), 13.0], [V.call(0, -32), 8.0], [V.call(-24, -20), 6.0], [V.call(-28, 8), 5.0], [V.call(-45, 15), 3.0], [V.call(-48.6, -20), 6.0], [V.call(-48.6, -29), 4.0], [V.call(-40, -33), 4.0], [V.call(-31, -33), 3.0], [V.call(-37.6, -9.4), 3.0], [V.call(-66, 22), 6.0], [V.call(-66, 32), 4.0],
		[V.call(31, -24), 4.0], [V.call(43, -24), 7.0], [V.call(52, -21), 5.0], [V.call(51, -12), 5.0], [V.call(59, -5), 13.0], [V.call(59, 12), 7.0], [V.call(18, 8), 8.0], [V.call(46, 29), 7.0], [V.call(31, 49), 6.0], [V.call(41.5, 49), 4.0], [V.call(48, 49), 3.0], [V.call(56, 49), 6.0], [V.call(-14, 38), 11.5], [V.call(-38, 54), 4.0], [V.call(-50, 54), 3.0], [V.call(-60, 54), 4.0], [V.call(-64, 54), 4.0],
		[V.call(0, 60), 7.0], [V.call(8, 54), 2.5], [V.call(-10.6, -15), 2.0], [V.call(-70, 40), 2.5], [V.call(66, -58), 2.5], [V.call(14, -42.6), 3.0], [V.call(20, 43), 3.0]],
	"objets": [
		# l'entree : la queue de lave et la tortue
		{"g": "passage", "id": "retour_vallee_v", "p": V.call(0, -71), "a": 0.0, "vers": "vallee", "mains": 0, "entrer": "Retourner dans la Vallée des Fougères", "arrive": Vector3(40, 0, 66.5), "cap": PI},
		{"g": "source", "id": "tortue", "p": V.call(4, -50.8), "h": -0.6, "a": 2.6}, {"g": "ambre", "p": V.call(4, -50.7), "h": 0.0}, {"g": "panneau", "p": V.call(-3.4, -54.4), "a": 0.4, "txt": ["La Queue de Ronron. De la lave, bien chaude. Le bois y brûle, la glace y fond.", "Mais ce gros caillou, là, il flotte. Et il a une tête."]}, {"g": "ambre", "p": V.call(-7.5, -58)},
		# Bouillotte-les-Bains
		{"g": "decor", "m": "portevapeur", "p": V.call(0, -36.4), "a": PI, "r": 0.0}, {"g": "decor", "m": "hutteronde", "p": V.call(-11.8, -26.4), "a": 0.7, "r": 2.0, "lum": "#ffc46a", "lum_y": 1.0}, {"g": "decor", "m": "hutteronde", "p": V.call(11.8, -26.4), "a": -0.7, "r": 2.0, "lum": "#ffc46a", "lum_y": 1.0}, {"g": "decor", "m": "hutteronde", "p": V.call(11.2, -11.4), "a": -1.6, "r": 2.0, "lum": "#ffc46a", "lum_y": 1.0},
		{"g": "cuve", "p": V.call(-5.6, -22.4), "a": 0.5}, {"g": "cuve", "p": V.call(6.2, -21.6), "a": -0.6}, {"g": "cuve", "p": V.call(4.8, -11.0), "a": 3.6}, {"g": "decor", "m": "etendoir", "p": V.call(-3.8, -31.6), "a": 0.3, "r": 0.0, "b": Vector3(2.6, 1.8, 0.4)}, {"g": "decor", "m": "etendoir", "p": V.call(4.4, -31.4), "a": -0.4, "r": 0.0, "b": Vector3(2.6, 1.8, 0.4)}, {"g": "decor", "m": "coussinet", "p": V.call(-1.6, -27.6), "a": 0.0, "r": 0.0, "b": Vector3(2.2, 0.0, 2.2)}, {"g": "decor", "m": "grelotgeant", "p": V.call(14.4, -17.6), "a": -0.8, "r": 1.0},
		{"g": "source", "id": "feu", "p": V.call(0, -17)}, {"g": "pnj", "m": "bassine", "nom": "Parrain Bassine", "p": V.call(2.8, -18.8), "a": 2.8, "id": "bassine", "s": 1.05, "bain": Vector3(6.2, 0.0, -21.6)}, {"g": "pnj", "m": "braisette", "nom": "Marraine Braisette", "p": V.call(-4.2, -13.8), "a": 2.4, "id": "braisette", "bain": Vector3(-5.6, 0.0, -22.4)}, {"g": "pnj", "m": "suie", "nom": "Suie", "p": V.call(-7.2, -10.4), "a": 2.2, "id": "suie", "s": 0.8},
		{"g": "panierchats", "p": V.call(-9.8, -8.6), "a": 2.2}, {"g": "voyage", "id": "volcan_village", "p": V.call(-10.6, -15), "a": 1.6}, {"g": "ambre", "p": V.call(-14.6, -28)}, {"g": "ambre", "p": V.call(13.4, -8.4)},
		# le lac Moustache et l'Anse aux Piments
		{"g": "panneau", "p": V.call(-23.8, -15.6), "a": 2.2, "txt": ["Le lac Moustache. Trop large pour sauter.", "La tortue dort. Sauf si ça sent bon."]}, {"g": "pimentier", "p": V.call(-47.2, -20)}, {"g": "source", "id": "piment", "p": V.call(-49.0, -17.2), "a": 1.2}, {"g": "chute", "p": V.call(-40.8, -14.2), "h": 0.0, "haut": 11.0}, {"g": "flamme", "p": V.call(-47.4, -26.0)}, {"g": "bouchon", "id": "bouchon_1", "p": V.call(-48.6, -28), "a": 0.0},
		{"g": "panneau", "p": V.call(-51.0, -22.0), "a": 0.9, "txt": ["Le piment boum sent très bon. Tout le monde l'aime, ici.", "Mais quand il a chaud, il gonfle, il gonfle… Recule de trois pas !"]}, {"g": "ambre", "p": V.call(-40, -33)}, {"g": "oeuf", "id": "oeuf_crique_v", "don": "ambres", "p": V.call(-38.4, -8.6), "a": 0.9},
		# le canal des Moustaches et la Patte de l'ouest
		{"g": "panneau", "p": V.call(-26.4, 11.6), "a": 2.2, "txt": ["Le canal des Moustaches mène à la Patte de l'ouest. Il tourne, et il tourne encore.", "La tortue suit ce qui sent bon. Et si ce qui sent bon… te suivait, toi ?"]}, {"g": "flamme", "p": V.call(-41, 10.6), "h": 0.0}, {"g": "flamme", "p": V.call(-51.6, 14), "h": 0.0}, {"g": "flamme", "p": V.call(-46.4, 19.5), "h": 0.0}, {"g": "flamme", "p": V.call(-56, 19.4), "h": 0.0},
		{"g": "chaton", "id": "chaton_2", "p": V.call(-44.6, 15), "a": -1.5}, {"g": "patte", "id": "patte_o", "p": V.call(-68.4, 21.6), "a": PI / 2, "c": "#ffb02e", "ciel": 22.0}, {"g": "porte", "id": "porte_o", "cond": ["patte_o"], "p": V.call(-66, 29), "a": 0.0}, {"g": "ambre", "p": V.call(-63.4, 24.6)}, {"g": "panneau", "p": V.call(-63.2, 34.4), "a": 0.4, "txt": ["Une porte sans poignée. Elle s'ouvre de l'autre côté."]},
		# la Cuvette et le geyser
		{"g": "bouchon", "id": "bouchon_2", "p": V.call(34.4, -24), "a": PI / 2}, {"g": "panneau", "p": V.call(28.6, -20.4), "a": 0.8, "txt": ["Un bouchon de basalte, avec une spirale rouge. Aucune tête n'est assez dure pour ça.", "Il faudrait un grand boum. Et pour un grand boum, un piment, et du feu."]}, {"g": "geyser", "p": V.call(44.6, -27.0)}, {"g": "pierre", "p": V.call(44.6, -27.0)}, {"g": "chaton", "id": "chaton_1", "p": V.call(44.6, -27.0), "sur": true},
		{"g": "source", "id": "geyser", "p": V.call(41.4, -20.8), "a": 0.0}, {"g": "panneau", "p": V.call(39.6, -26.8), "a": 0.9, "txt": ["Le geyser respire. Compte avec lui : il se repose, il fait des bulles, il pousse !", "Il soulève les pierres, et ce qu'il y a dessus. Entre les orteils, il ne fait que des chatouilles."]}, {"g": "ambre", "p": V.call(51.6, -24.6), "h": 5.6},
		# le Champ des Soupirs et la Patte de l'est
		{"g": "arcade", "p": V.call(62.1, -8.85), "h": 2.86, "a": 1.289}, {"g": "decor", "m": "spirale", "p": V.call(61.5, -9.02), "h": 2.88, "a": 0.0, "r": 0.0}, {"g": "fuite", "id": "fuite_1", "p": V.call(66, 2.5), "fini": "patte_e"}, {"g": "fuite", "id": "fuite_2", "p": V.call(61.5, -9), "h": -0.42, "fini": "patte_e"}, {"g": "couvercle", "id": "couvercle_e", "p": V.call(59, 5.9), "hauts": [2.5, 5.0, 10.5], "fuites": ["fuite_1", "fuite_2"], "fini": "patte_e"},
		{"g": "panneau", "p": V.call(55.0, 2.8), "a": 2.6, "txt": ["Le couvercle monte, mais il est tout mou : son souffle s'échappe par deux petites bouches.", "L'une siffle dans l'herbe, l'autre au milieu de la mare. Un bouchon qui nage, ça existe ?"]}, {"g": "voile", "id": "voile_e", "p": V.call(59, 7.6), "h": 10.5, "l": 5.6, "cond": ["fuite_1", "fuite_2"], "libre": "patte_e", "dit": "Trop chaud ! Tant que ça fuit en bas, la vapeur s'échappe par ici."}, {"g": "patte", "id": "patte_e", "p": V.call(59, 16.0), "a": PI, "c": "#ff6f9f", "ciel": 15.0}, {"g": "chaton", "id": "chaton_3", "p": V.call(62.2, 14.6), "a": -2.0}, {"g": "ambre", "p": V.call(56, 14.2)}, {"g": "ambre", "p": V.call(70.0, -6.6), "h": 2.95},
		# les Douves et la Patte du sud
		{"g": "panneau", "p": V.call(28.4, 45.6), "a": 2.2, "txt": ["Les Douves. Au-dessus de la lave, la liane-pont brûle d'un bout à l'autre.", "Quel dommage. Ou quelle chance."]}, {"g": "voile", "id": "voile_s", "p": V.call(40.4, 49), "h": 0.0, "a": PI / 2, "l": 9.6, "cond": ["bouchon_3"]}, {"g": "bouchon", "id": "bouchon_3", "p": V.call(43.9, 49), "a": PI / 2}, {"g": "patte", "id": "patte_s", "p": V.call(58.6, 49), "a": -PI / 2, "c": "#b06bff", "ciel": 22.0}, {"g": "ambre", "p": V.call(55, 52.4)}, {"g": "ambre", "p": V.call(55, 45.6)},
		# la Cheminee bouchee : le bouquet
		{"g": "cheminee", "p": V.call(46, 28), "a": 0.0, "bouchon": "bouchon_c"}, {"g": "bouchon", "id": "bouchon_c", "p": V.call(46, 29.75), "a": 0.0, "perche": 6.4}, {"g": "flamme", "p": V.call(44.6, 31.0)}, {"g": "panneau", "p": V.call(49.6, 34.4), "a": 2.8, "txt": ["La vieille Cheminée est bouchée, là-haut. Elle rêve d'un bouquet.", "Un piment allumé reste allumé, même quand on l'emporte."]}, {"g": "oeuf", "id": "oeuf_cheminee", "don": "ocre", "p": V.call(49.4, 31.6), "a": 0.6, "cond": ["bouchon_c"]},
		# le couloir de la Bombe
		{"g": "voile", "id": "voile_b", "p": V.call(-41.5, 54), "h": 0.0, "a": PI / 2, "l": 4.4, "cond": ["bouchon_4"]}, {"g": "flamme", "p": V.call(-57.4, 52.9)}, {"g": "bouchon", "id": "bouchon_4", "p": V.call(-59.8, 54), "a": PI / 2}, {"g": "panneau", "p": V.call(-34.6, 51.0), "a": 0.8, "txt": ["Tout droit, tout au fond : une flamme, puis un bouchon. Et trop chaud pour y aller.", "Je connais quelqu'un qui marche tout droit et qui ne pose jamais de questions. Il a six pattes."]}, {"g": "oeuf", "id": "oeuf_bombe", "don": "vie", "p": V.call(-65, 54), "a": PI / 2}, {"g": "ambre", "p": V.call(-63.4, 56.4)},
		# l'etang des Marmites
		{"g": "brasero", "id": "mar1", "p": V.call(-14, 32.5), "fait": "marmites", "cercle": ["mar1", "mar2", "mar3"]}, {"g": "brasero", "id": "mar2", "p": V.call(-9.2, 40.8), "fait": "marmites", "cercle": ["mar1", "mar2", "mar3"]}, {"g": "brasero", "id": "mar3", "p": V.call(-18.8, 40.8), "fait": "marmites", "cercle": ["mar1", "mar2", "mar3"]}, {"g": "oeuf", "id": "oeuf_marmites", "don": "ocre", "p": V.call(-2.6, 34), "a": 0.5, "cond": ["marmites"]}, {"g": "panneau", "p": V.call(-3.0, 43.0), "a": 1.2, "txt": ["Trois marmites au milieu de l'étang. Il faut les allumer toutes, avant que la première s'éteigne.", "Une lanterne qui nage, ce serait bien pratique."]},
		# les Cloquettes, la course la plus lente du monde
		{"g": "camp", "id": "camp_v", "m": "cloquette", "p": V.call(18, 8), "n": 3, "r": 10.0}, {"g": "oeuf", "id": "oeuf_cloquettes", "don": "ambres", "p": V.call(18, 8), "cond": ["camp_v"]}, {"g": "panneau", "p": V.call(7.6, 9.6), "a": 1.2, "txt": ["Attention, Cloquettes ! Ça bondit, et ça brûle les mollets.", "Mais leur gourmandise les perdra : pose un piment, et recule."]},
		{"g": "course", "id": "course_v", "p": V.call(14, -42.8), "a": PI, "temps": 34.0, "pts": [Vector3(21, 0, -46.6), Vector3(29, 0, -47.7), Vector3(37, 0, -45.4), Vector3(45, 0, -47.4), Vector3(53, 0, -46.4), Vector3(61, 0, -48.8)]}, {"g": "oeuf", "id": "oeuf_course_v", "don": "ambres", "p": V.call(17.0, -41.6), "a": 0.4, "cond": ["course_v"]}, {"g": "panneau", "p": V.call(10.6, -42.2), "a": 0.3, "txt": ["La course la plus lente du monde ! À dos de tortue, un piment au bout de la liane.", "Six anneaux, au milieu de la lave. La foule bâille déjà d'impatience."]},
		# les chatons curieux
		{"g": "chaton", "id": "chaton_4", "p": V.call(-70, 40), "a": 1.2}, {"g": "chaton", "id": "chaton_5", "p": V.call(66, -58), "a": -0.8},
		# la tete du chat
		{"g": "frontchat", "p": V.call(0, 67.4), "h": 0.0, "a": PI}, {"g": "passage", "id": "porte_panier", "p": V.call(0, 65.6), "a": PI, "s": 1.1, "vers": "panier", "mains": 0, "cond": ["patte_o", "patte_e", "patte_s"], "entrer": "Entrer dans le Panier", "sans": ["Un museau de pierre, grand comme trois huttes. Il fait la tête, les yeux fermés.", "Il a froid aux pattes, le pauvre. Il faut réchauffer les trois."]}, {"g": "voyage", "id": "volcan_sud", "p": V.call(8, 54), "a": 2.6},
		{"g": "decor", "m": "pelotedecor", "p": V.call(-7.4, 58.6), "a": 0.7, "r": 0.9}, {"g": "decor", "m": "pelotedecor", "p": V.call(20, 43), "a": 2.0, "r": 0.9}, {"g": "decor", "m": "lampelave", "p": V.call(-4.4, 62.4), "a": 0.0, "r": 0.4, "lum": "#ff9a6a"}, {"g": "decor", "m": "lampelave", "p": V.call(4.4, 62.4), "a": 0.0, "r": 0.4, "lum": "#ff9a6a"},
		{"g": "ambre", "p": V.call(-24, 30)}, {"g": "ambre", "p": V.call(24, 18)}, {"g": "ambre", "p": V.call(64, 34)}, {"g": "ambre", "p": V.call(-34, 40)}, {"g": "ambre", "p": V.call(-62, -58)}, {"g": "ambre", "p": V.call(28, 60)}, {"g": "ambre", "p": V.call(-22, -40)}, {"g": "ambre", "p": V.call(30, -38)}, {"g": "ambre", "p": V.call(-20, 66)},
	]}

static func objectif(m: Monde) -> String:
	var n := MecaVolcan.eveillees(); var p: Vector3 = m.heros.global_position
	if Etat.fait("ronron"): return "Ronron ronronne, les bains fument. Il reste des trésors à trouver !" if Etat.fait("vu_desert") else "Ronron ronronne. Une porte s'est ouverte tout à l'est de la Vallée !"
	if p.z < -46 and not Etat.fait("vu_bassine"): return "Touche ce drôle de caillou, sur la lave" if not Etat.connus.has("tortue") else "Passe la lave sur le dos de la tortue"
	if not Etat.fait("vu_bassine") and n < 3: return "Parle à Parrain Bassine, à Bouillotte-les-Bains"
	if not Etat.connus.has("tortue") and n < 3: return "Touche le drôle de caillou qui flotte sur la lave, au nord du village"
	if not Etat.connus.has("piment") and n < 3: return "Trouve ce qui sent si bon, de l'autre côté du lac Moustache"
	return "Réchauffe les trois Pattes de Ronron (%d sur 3)" % n if n < 3 else "Entre dans le Panier, tout au sud"

static func parler(_m: Monde, x: Mecanisme) -> Array:
	var l: Array = []; var n := MecaVolcan.eveillees()
	match x.id:
		"bassine":
			if Etat.fait("ronron"): l = ["Trente-huit degrés. J'ai pleuré dans mon bain, ça l'a un peu salé.", "Tu entends ? Il ronronne. Les galets dansent au fond de la cuve. Merci, petit poilu."]
			elif not Etat.fait("vu_bassine") and n < 3: Etat.faire("vu_bassine"); l = ["Entre, entre ! L'eau est… glacée. Pardon. D'habitude, Ronron ronronne et ça chauffe tout seul.", "Il a pris froid aux pattes. Un chat qui a froid aux pattes, c'est un chat qui boude. Alors un volcan, tu penses.", "Trois Pattes dépassent : à l'ouest au bout du canal, à l'est tout en haut, au sud derrière les douves.", "Pose ta main contre la sienne. Et va donc voir au lac Moustache : ça sent rudement bon, en face."]
			elif n < 3:
				l = ["Plus qu'une Patte, et je me savonne !" if n == 2 else "Il a encore froid à %d Pattes. Moi aussi, d'ailleurs." % (3 - n)]
				if not Etat.connus.has("tortue"): l.append("Tu as vu la Queue, au nord ? Il y a un caillou qui flotte, et il a une tête. Pose la main dessus !")
				elif not Etat.connus.has("piment"): l.append("Va voir au lac Moustache, à l'ouest. La tortue connaît le chemin : laisse-la faire.")
				else:
					if not Etat.fait("patte_o"): l.append("À l'ouest, la tortue suit son nez. Tiens le piment au bout de ta liane, debout sur son dos.")
					if not Etat.fait("patte_e"): l.append("À l'est, le couvercle manque de souffle. Moi, quand mon bain fuit, je bouche.")
					if not Etat.fait("patte_s"): l.append("Au sud, tu dis que ta liane brûle ? Tant mieux ! Enfin, ça dépend pour qui.")
			else: l = ["Trois Pattes bien chaudes ! Et là-bas, au sud, ses yeux se sont ouverts.", "Entre par la bouche. Et s'il te plaît, ne lui dis pas « minou »."]
		"braisette":
			if Etat.ambres >= 14 and not Etat.fait("troc_v"): Etat.ambres -= 14; Etat.ocre_max += 1; Etat.faire("troc_v"); Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["Quatorze perles d'ambre ! Je vais enfin pouvoir décorer ma louche.", "Tiens, un pot d'ocre. Il a un petit goût."]
			elif Etat.fait("ronron"): l = ["Le bouillon mijote tout seul, maintenant. Merci, Ronron !", "Tu en reprendras bien un bol ? Il n'y a que douze piments."]
			else: l = ["Ma soupe est très douce. Il n'y a que onze piments. Tu tousses ? C'est la fumée.", "Ici, tout le monde aime le piment. Les tortues, les Cloquettes, même le gros. Surtout le gros."]
			if not Etat.fait("troc_v"): l.append("Et si tu trouves quatorze perles d'ambre, j'ai un pot d'ocre pour toi.")
		"suie":
			var c := MecaVolcan.chatons()
			if c >= 5 and not Etat.fait("merci_suie"): Etat.faire("merci_suie"); Etat.vie_max += 1; Etat.vie = Etat.vie_max; Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["Un, deux, trois, quatre, Gustave ! Ils sont tous là !", "Tiens, c'est ma braise de poche. Elle est tiède, comme un ventre de chat."]
			elif Etat.fait("merci_suie"): l = ["Quand je serai grande, je serai un volcan."]
			else: l = ["J'avais cinq chatons de braise. J'ai compté jusqu'à cinq, et après il n'y en avait plus. (%d sur 5)" % c, "On les entend ronronner quand on est tout près. Sauf Gustave, lui il ronfle."]
	return l
