extends RefCounted
# Region 4 : la Toundra des Mammoutons. Une riviere, un village d'igloos, un lac gele a l'ouest, le col des grands souffles au nord-ouest, la grande glissade a l'est.
const LAC := Vector2(-42, 14); const COL := Vector2(0.534, 0.845)   # le vent du col souffle vers le sud-est
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	var r := {
	"nom": "Toundra des Mammoutons", "taille": 160.0, "pas": 0.5, "base": 0.0, "houle": 0.35, "eau": -0.45, "depart": Vector3(0, 0, 64), "musique": "toundra", "bord": 73.0, "palette": "toundra",
	"blancs": [[V.call(-68, 14), 12.0, "cristal_v"], [V.call(-51, -58), 17.0, "cristal_r"], [V.call(56, 38), 12.0, "cristal_b"]],
	"buts": [["cristal_v", "cristal", "#4dffa0"], ["cristal_r", "cristal", "#ff72c4"], ["cristal_b", "cristal", "#5ab4ff"]], "buts_finis": "Les trois rubans dansent ensemble. Au nord, le glacier s'est ouvert !",
	"carte": {"mots": [[V.call(0, 12), "Moufleville"], [V.call(0, 69), "Vallée"], [V.call(14, -66), "Glacier"], [V.call(-42, 27), "Lac Miroir"], [V.call(-22, -26), "Col des Souffles"], [V.call(58, -44), "Grande Glissade"], [V.call(30, 22), "Roulaneiges"], [V.call(-46, 66), "Étang"], [V.call(12, -22), "Carillon"]],
		"buts": [["cristal_v", V.call(-69, 14), "#4dffa0"], ["cristal_r", V.call(-52, -58), "#ff72c4"], ["cristal_b", V.call(56, 40), "#5ab4ff"]]},
	"formes": [
		# la porte du sud, vers la vallee
		["boite", V.call(0, 77), V.call(9, 6.5), 6.5], ["couloir", V.call(0, 62), V.call(0, 69.4), 2.6, 0.0],
		# la riviere, et l'etang de l'ile
		["riviere", [V.call(-82, 47), V.call(-50, 44), V.call(-22, 47), V.call(0, 44), V.call(24, 48), V.call(46, 55), V.call(82, 55)], 3.6, -2.8], ["lac", V.call(-46, 62), 9.5, -2.8], ["fosse", V.call(-46, 62), 2.4, 0.25],
		# le massif de l'ouest et du nord-ouest, creuse par le col
		["boite", V.call(-42, -28), V.call(38, 14), 8.0], ["boite", V.call(-16, -62), V.call(10, 22), 8.0], ["boite", V.call(-54, -9), V.call(5, 7), 6.5], ["boite", V.call(-72, 14), V.call(11, 10), 6.5],
		["couloir", V.call(-9, -10), V.call(-34, -49.5), 4.5, 0.0], ["fosse", V.call(-36, -54), 7.5, 0.0], ["couloir", V.call(-24.4, -33.8), V.call(-15.1, -39.7), 2.4, 0.0], ["fosse", V.call(-15.1, -39.7), 3.6, 0.0],
		["fosse", V.call(-53, -59), 12.0, -2.8], ["fosse", V.call(-53, -59), 5.2, 3.6],
		# le lac Miroir, ses trous de glace fine, et le creux du cristal vert
		["glace", LAC, 19.0, 0.0], ["fosse", V.call(-42, 2), 4.6, -2.8], ["fosse", V.call(-42, 2), 1.0, 0.0], ["couloir", V.call(-54, 1), V.call(-54, 8.6), 2.6, -2.8], ["couloir", V.call(-54, 0), V.call(-54, -18), 1.45, -2.8], ["fosse", V.call(-54, -17.8), 1.0, 0.0],
		["couloir", V.call(-59, 14), V.call(-66, 14), 1.9, 0.0], ["fosse", V.call(-69, 14), 4.6, 0.0],
		# la grande glissade : la rampe, la piste entre ses deux bords, le tremplin, le ravin, puis le creux du cristal bleu
		["rampe", V.call(56, -59), 19.4, V.call(56, -4), 11.4, 8.0], ["fosse", V.call(56, -60), 8.5, 19.4], ["boite", V.call(58, 26), V.call(14, 21), 12.0],
		["fosse", V.call(56, -60), 6.0, 17.5], ["piste", [Vector3(56, 17.5, -56), Vector3(56, 8.0, -9), Vector3(56, 10.2, -1)], 4.0], ["piste", [Vector3(56, 7.5, 5.4), Vector3(56, 4.2, 26)], 4.0],
		["couloir", V.call(56, 30), V.call(56, 37), 3.2, 4.2], ["fosse", V.call(56, 38), 5.6, 4.2], ["rampe", V.call(50, 38), 4.2, V.call(42, 38), 8.4, 1.9], ["ravin", [V.call(38, 1.5), V.call(82, 1.5)], 3.9, -5.0],
		["couloir", V.call(43, -57), V.call(54, -60), 2.3, 17.5], ["rampe", V.call(28, -24), 0.0, V.call(43, -57), 17.5, 2.3],
		["gel", [V.call(56, -52), V.call(56, -14)], 2.2],
		# le glacier du nord
		["boite", V.call(14, -76), V.call(21, 9), 9.0], ["couloir", V.call(14, -60), V.call(14, -70), 2.8, 0.0],
		# le carillon : une patinoire et son canal
		["boite", V.call(24, -43), V.call(4.6, 6), 5.5], ["glace", V.call(12, -31), 8.0, 0.0], ["couloir", V.call(12, -34), V.call(22, -34), 2.3, 0.0], ["gel", [V.call(12, -34), V.call(23, -34)], 2.2], ["couloir", V.call(22, -37.6), V.call(22, -46), 1.4, -2.8], ["fosse", V.call(22, -46), 1.0, 0.0],
		["chemin", [V.call(0, 70), V.call(0, 50)], 1.5], ["chemin", [V.call(0, 38), V.call(0, 18), V.call(0, 6), V.call(-8, -8)], 1.4], ["place", V.call(0, 17), 8.0], ["chemin", [V.call(0, 18), V.call(-12, 16), V.call(-22, 14)], 1.2],
		["chemin", [V.call(0, 8), V.call(8, -6), V.call(8, -20)], 1.2], ["chemin", [V.call(8, -6), V.call(20, -14), V.call(28, -24)], 1.2], ["chemin", [V.call(8, -20), V.call(1, -32), V.call(4, -48), V.call(14, -56), V.call(14, -68)], 1.3], ["place", V.call(14, -55), 4.0],
		["chemin", [V.call(0, 18), V.call(16, 22), V.call(38, 36)], 1.1],
	],
	"decor": {"sapin": 120, "rocneige": 24, "pic": 20, "buisson": 40, "menhir": 5, "perceneige": 280, "brindille": 2600},
	"libre": [[V.call(0, 64), 5.0], [V.call(0, 52), 5.0], [V.call(0, 37), 4.0], [V.call(0, 17), 10.0], [V.call(-12, 27), 6.0], [LAC, 20.0], [V.call(-24, 14), 4.0], [V.call(-54, -10), 4.0], [V.call(-7, -7), 5.0], [V.call(-21, -29), 5.0], [V.call(-14, -17), 5.0], [V.call(-30, -42), 6.0], [V.call(-15.1, -39.7), 4.0], [V.call(-36, -54), 7.5], [V.call(-53, -59), 6.0],
		[V.call(56, -60), 9.0], [V.call(56, -44), 8.5], [V.call(56, -30), 8.5], [V.call(56, -16), 8.5], [V.call(56, -4), 8.5], [V.call(56, 14), 8.0], [V.call(56, 28), 8.0], [V.call(56, 38), 7.0], [V.call(44, 38), 5.0], [V.call(39, 38), 5.0], [V.call(30, -28), 4.0], [V.call(36, -41), 5.0], [V.call(42, -54), 5.0],
		[V.call(14, -58), 5.5], [V.call(14, -66), 5.0], [V.call(12, -31), 10.0], [V.call(20, -34), 5.0], [V.call(22, -42), 5.0], [V.call(30, 14), 8.0], [V.call(-46, 62), 3.5], [V.call(-34, 60), 3.0], [V.call(28, 62), 3.5], [V.call(-64, 32), 3.5], [V.call(38, -6), 3.5], [V.call(66, 64), 3.5], [V.call(5.4, -50), 2.5], [V.call(-9.6, 16.4), 2.0]],
	"objets": [
		# l'entree : la riviere et le glacon
		{"g": "passage", "id": "retour_vallee_t", "p": V.call(0, 71), "a": PI, "vers": "vallee", "mains": 0, "entrer": "Retourner dans la Vallée des Fougères", "arrive": Vector3(-36, 0, -66.5), "cap": 0.0},
		{"g": "source", "id": "glacon", "p": V.call(4.2, 53.4), "a": 0.4}, {"g": "panneau", "p": V.call(-3.4, 53.0), "a": 0.5, "txt": ["La rivière est trop froide pour nager. Mais la glace, elle, flotte.", "Peins un glaçon sur l'eau : il devient un radeau. Monte dessus, et peins le suivant devant toi."]}, {"g": "ambre", "p": V.call(-7, 60)},
		# Moufleville
		{"g": "igloo", "p": V.call(-8.2, 10.6), "a": 0.9}, {"g": "igloo", "p": V.call(8.6, 11.4), "a": -1.0}, {"g": "igloo", "p": V.call(9.6, 23.4), "a": -2.2}, {"g": "decor", "m": "sechoir", "p": V.call(4.4, 26.4), "a": 0.3, "r": 0.0, "b": Vector3(2.6, 2.0, 0.5)}, {"g": "decor", "m": "defenses", "p": V.call(0, 28.6), "a": 0.0, "r": 0.0}, {"g": "decor", "m": "defenses", "p": V.call(0, 5.4), "a": 0.0, "r": 0.0},
		{"g": "source", "id": "feu", "p": V.call(0, 17)}, {"g": "pnj", "m": "givre", "nom": "Mama Givre", "p": V.call(2.8, 18.8), "a": 0.4, "id": "givre"}, {"g": "pnj", "m": "moufle", "nom": "Oncle Moufle", "p": V.call(-4.0, 13.4), "a": 0.6, "id": "moufle", "s": 1.08}, {"g": "pnj", "m": "flocon", "nom": "Flocon", "p": V.call(-7.0, 24.0), "a": 0.9, "id": "flocon", "s": 0.8},
		{"g": "enclos", "p": V.call(-12.4, 27.6), "r": 2.6}, {"g": "voyage", "id": "toundra_village", "p": V.call(-9.6, 16.4), "a": 1.3}, {"g": "ambre", "p": V.call(-8.2, 7.2)}, {"g": "ambre", "p": V.call(12.6, 25.6)},
		# le lac Miroir : une cloche tout droit, une cloche au coin
		{"g": "fine", "p": V.call(-42, 2), "h": 0.0, "r": 5.0}, {"g": "cloche", "id": "cloche_a", "p": V.call(-42, 2), "h": 0.0, "ton": 1.0, "dit": "Une cloche a sonné ! La porte de glace a frémi."},
		{"g": "fine", "p": V.call(-54, 5.05), "h": 0.0, "t": V.call(6.0, 14.3)}, {"g": "fine", "p": V.call(-54, -10.4), "h": 0.0, "t": V.call(3.4, 16.6)}, {"g": "virage", "p": V.call(-54, 13.3), "h": 0.0, "a": PI / 2, "tour": 2, "fini": "cloche_b"}, {"g": "cloche", "id": "cloche_b", "p": V.call(-54, -17.6), "h": 0.0, "ton": 0.8, "dit": "La cloche du canal a sonné ! La porte de glace a frémi."},
		{"g": "panneau", "p": V.call(-26.6, 20.4), "a": 1.0, "txt": ["Deux cloches gardent la porte de l'ouest. Elles aiment les gros coups, pas les petites mains.", "Sur la glace, un glaçon poussé file tout droit. La glace fine le porte, mais elle ne porte pas Ougo."]}, {"g": "panneau", "p": V.call(-50.2, 22.4), "h": 0.0, "a": 0.4, "txt": ["Le mur courbe renvoie ce qui glisse, dans le sens de sa flèche.", "On peut le tourner avec la main."]},
		{"g": "porte", "id": "porte_lac", "cond": ["cloche_a", "cloche_b"], "libre": "cristal_v", "p": V.call(-63.0, 14), "a": PI / 2}, {"g": "cristal", "id": "cristal_v", "p": V.call(-70.2, 14), "a": PI / 2, "c": "#4dffa0"}, {"g": "ambre", "p": V.call(-67.4, 11)},
		# le col des Grands Souffles
		{"g": "vent", "p": V.call(-21.5, -29.75), "h": 0.0, "a": 0.563, "demi": V.call(6.4, 21.0)}, {"g": "panneau", "p": V.call(-3.6, -4.4), "a": 0.6, "txt": ["Le col des Grands Souffles. Compte avec moi : un temps calme, puis la rafale.", "Quand le vent se lève, cache-toi derrière un abri. S'il n'y en a pas, fais-en un."]},
		{"g": "abri", "p": V.call(-11.6, -17.4), "a": 0.563}, {"g": "abri", "p": V.call(-18.2, -24.0), "a": 0.563}, {"g": "abri", "p": V.call(-31.0, -41.0), "a": 0.563},
		{"g": "murglace", "id": "mur_col", "p": V.call(-20.5, -36.3), "a": -1.007}, {"g": "panneau", "p": V.call(-27.6, -33.0), "a": 1.6, "txt": ["Derrière ce mur de glace, quelqu'un hulule.", "Le feu fait fondre la glace. Mais ici le vent souffle les feux : il leur faut une pierre pour s'abriter."]},
		{"g": "source", "id": "chouette", "p": V.call(-14.6, -40.0), "a": -1.0}, {"g": "ambre", "p": V.call(-13.4, -37.6)}, {"g": "panneau", "p": V.call(-16.4, -41.0), "a": -0.4, "txt": ["Peins la chouette au-dessus d'une chose : elle l'emporte tout droit, très haut, puis la lâche.", "Pour voler toi-même : attrape-la avec la liane, puis inverse la liane."]},
		{"g": "cristal", "id": "cristal_r", "p": V.call(-54.6, -60.2), "a": 1.0, "c": "#ff72c4"}, {"g": "panneau", "p": V.call(-33.4, -59.4), "a": -0.3, "txt": ["Le Cristal rose dort sur son rocher, au milieu de l'eau.", "Trop loin pour sauter, trop haut pour les radeaux. La chouette, elle, s'en moque."]}, {"g": "ambre", "p": V.call(-30.6, -52)}, {"g": "oeuf", "id": "oeuf_col", "don": "vie", "p": V.call(-51.0, -56.0), "a": 0.9, "cond": ["cristal_r"]},
		# la Grande Glissade
		{"g": "source", "id": "traineau", "p": V.call(52.6, -60.6), "a": 1.1}, {"g": "panneau", "p": V.call(52.4, -56.4), "a": 0.8, "txt": ["La Grande Glissade ! Peins le traîneau face à la pente et monte dessus. Penche-toi pour tourner.", "Garde ta vitesse : il y a un saut au bout, et un mur de neige derrière.", "Derrière toi, la porte mène à la Très Grande Glissade : une course bien plus longue, pleine de sauts et d'anneaux."]}, {"g": "panneau", "p": V.call(24.6, -21.6), "a": 0.4, "txt": ["Le sentier de la Grande Glissade. Ça grimpe !", "Oncle Moufle y a laissé son plus beau traîneau, tout en haut."]},
		{"g": "congere", "id": "mur_neige", "p": V.call(56, 30.4), "h": 4.2, "a": PI}, {"g": "cristal", "id": "cristal_b", "p": V.call(57.6, 41.0), "h": 4.2, "a": PI, "c": "#5ab4ff"}, {"g": "ambre", "p": V.call(60, 37), "h": 4.2}, {"g": "ambre", "p": V.call(43.4, 38)}, {"g": "ambre", "p": V.call(43, -57)},
		{"g": "course", "id": "course_t", "p": V.call(59.6, -61.6), "a": -0.8, "temps": 9.0, "pts": [Vector3(56, 0, -48), Vector3(54.4, 0, -38), Vector3(57.6, 0, -28), Vector3(54.6, 0, -18), Vector3(56, 0, -8)]}, {"g": "oeuf", "id": "oeuf_course_t", "don": "ambres", "p": V.call(60.4, -57.4), "a": -0.9, "cond": ["course_t"]},
		# le carillon : deux murs courbes, une seule poussee
		{"g": "virage", "p": V.call(12, -34), "h": 0.0, "a": 0.0, "tour": 3, "fini": "cloche_c"}, {"g": "virage", "p": V.call(22, -34), "h": 0.0, "a": PI, "tour": 1, "fini": "cloche_c"}, {"g": "fine", "p": V.call(22, -40.7), "h": 0.0, "t": V.call(3.2, 10.0)}, {"g": "cloche", "id": "cloche_c", "p": V.call(22, -45.9), "h": 0.0, "ton": 1.25, "dit": "Le carillon ! Un œuf s'est décoincé quelque part, tout près."},
		{"g": "oeuf", "id": "oeuf_carillon", "don": "ocre", "p": V.call(4.6, -37.6), "a": 0.8, "cond": ["cloche_c"]}, {"g": "panneau", "p": V.call(5.0, -24.4), "a": 0.5, "txt": ["Le carillon de Moufleville. Un glaçon, deux murs courbes, une cloche.", "Pars du sud, et regarde bien les flèches."]},
		# les Roulaneiges, l'ile de l'etang
		{"g": "camp", "id": "camp_t", "m": "roulaneige", "p": V.call(30, 14), "n": 3, "r": 12.0}, {"g": "oeuf", "id": "oeuf_roulaneiges", "don": "ambres", "p": V.call(30, 14), "cond": ["camp_t"]}, {"g": "panneau", "p": V.call(18.6, 16.4), "a": 0.7, "txt": ["Attention, Roulaneiges ! Elles tremblent, puis elles foncent tout droit.", "Cache-toi derrière un bloc : elles s'y écrasent. Et elles détestent le feu."]},
		{"g": "oeuf", "id": "oeuf_etang", "don": "ocre", "p": V.call(-46, 62), "a": 0.6},
		# les cinq mammoutons geles
		{"g": "gele", "id": "gele_1", "p": V.call(28, 62), "a": -0.9}, {"g": "gele", "id": "gele_2", "p": V.call(-64, 32), "a": 0.8}, {"g": "gele", "id": "gele_3", "p": V.call(38, -6), "a": -1.2}, {"g": "gele", "id": "gele_4", "p": V.call(-41.0, -52.0), "a": 0.9}, {"g": "gele", "id": "gele_5", "p": V.call(66, 64), "a": -2.2},
		# le glacier
		{"g": "decor", "m": "frontglace", "p": V.call(14, -67.4), "h": 0.0, "a": 0.0, "r": 0.0}, {"g": "passage", "id": "porte_glacier", "p": V.call(14, -65.4), "a": 0.0, "s": 1.1, "vers": "glacier", "mains": 0, "cond": ["cristal_v", "cristal_r", "cristal_b"], "entrer": "Entrer dans le Grand Sommeil", "sans": ["Une porte de glace, et dedans… quelqu'un ronfle. Très fort.", "Le ciel n'a pas encore toutes ses couleurs. Il faut réveiller les trois Cristaux d'aurore."]},
		{"g": "voyage", "id": "toundra_nord", "p": V.call(5.4, -50.0), "a": 0.7},
		{"g": "ambre", "p": V.call(-24, 58)}, {"g": "ambre", "p": V.call(40, 66)}, {"g": "ambre", "p": V.call(-66, 60)}, {"g": "ambre", "p": V.call(34, 40)}, {"g": "ambre", "p": V.call(66, -14)}, {"g": "ambre", "p": V.call(30, -52)}, {"g": "ambre", "p": V.call(-2, -34)}, {"g": "ambre", "p": V.call(-30, 36)},
		{"g": "passage", "id": "porte_glisse", "p": V.call(56, -65.4), "a": 0.0, "vers": "glissade", "mains": 0, "arc": true, "entrer": "Partir vers la Très Grande Glissade", "cap": PI / 2},
	]}
	for i in 11: var a := 0.9 + i * TAU / 12.0; r.objets.append({"g": "decor", "m": "barriere", "p": V.call(-12.4 + sin(a) * 4.0, 27.6 + cos(a) * 4.0), "a": a, "r": 0.0, "b": Vector3(2.0, 1.1, 0.25)})   # une ouverture vers le village
	return r

static func cristaux() -> int: return int(Etat.fait("cristal_v")) + int(Etat.fait("cristal_r")) + int(Etat.fait("cristal_b"))
static func objectif(m: Monde) -> String:
	if Etat.fait("mammouth"): return "Le Mammouth dort dans un vrai lit de neige. Il reste des trésors à trouver !" if Etat.fait("ronron") else ("Le Mammouth dort enfin ! Le volcan t'attend, au sud-est de la Vallée" if Etat.fait("vu_volcan") else "Le Mammouth dort enfin ! Une porte s'est ouverte au sud-est de la Vallée")
	if m.heros.global_position.z > 46 and not Etat.fait("vu_givre"): return "Touche le glaçon, puis passe la rivière" if not Etat.connus.has("glacon") else "Passe la rivière sur des glaçons"
	if not Etat.fait("vu_givre") and cristaux() < 3: return "Parle à Mama Givre, à Moufleville"
	return "Réveille les trois Cristaux d'aurore (%d sur 3)" % cristaux() if cristaux() < 3 else "Entre dans le glacier, tout au nord"

static func parler(_m: Monde, x: Mecanisme) -> Array:
	var l: Array = []
	match x.id:
		"givre":
			if Etat.fait("mammouth"): l = ["Tu entends ? Rien. Plus un seul ronflement ! Merci, petit tout-nu.", "Trois rubans dans le ciel, et des nuits enfin tranquilles. Moufleville te doit une montagne de soupe."]
			elif not Etat.fait("vu_givre") and cristaux() < 3: Etat.faire("vu_givre"); l = ["Mais tu es en peau de bête et pieds nus ! Viens près du feu. Moi, c'est Mama Givre.", "Le grand Mammouth marche en dormant. Il souffle, il souffle, et tout gèle. Même mes moustaches !", "Avant, les aurores le berçaient. Mais les trois Cristaux d'aurore se sont éteints, tout blancs.", "Un à l'ouest, derrière le lac. Un au nord-ouest, après le col. Un à l'est, au bout de la Grande Glissade."]
			elif cristaux() < 3:
				l = ["Plus qu'un ruban, et le ciel sera complet !" if cristaux() == 2 else "Il manque encore %d rubans dans le ciel." % (3 - cristaux())]
				if not Etat.fait("cristal_v"): l.append("À l'ouest, le lac Miroir garde deux cloches. Un glaçon bien lancé les fera sonner.")
				if not Etat.fait("cristal_r"): l.append("Au nord-ouest, le vent souffle par à-coups. Avance d'un abri à l'autre." if not Etat.connus.has("chouette") else "Ta chouette porte ce qu'on veut, même un petit poilu. Le Cristal rose est sur son rocher, après le col.")
				if not Etat.fait("cristal_b"): l.append("À l'est, un sentier grimpe jusqu'au sommet. Et de là-haut… Oncle Moufle te racontera.")
			else: l = ["Trois rubans ! Regarde comme ils dansent !", "Le glacier s'est ouvert, tout au nord. Va border notre Mammouth, et fais doucement : il ne faut jamais crier sur un somnambule."]
		"moufle":
			if Etat.ambres >= 12 and not Etat.fait("troc_t"): Etat.ambres -= 12; Etat.ocre_max += 1; Etat.faire("troc_t"); Sons.jouer("gagne", x.global_position); l = ["Douze perles d'ambre ! Ça fera de jolis grelots pour mes traîneaux.", "Tiens, un pot d'ocre. Il était gelé, je l'ai gardé sous ma moufle."]
			else: l = ["Oncle Moufle, faiseur de traîneaux ! Mon plus beau t'attend au sommet, à l'est.", "La règle : on le peint face à la pente, on monte, on se penche. Et on ne freine pas avant le saut !"] if not Etat.connus.has("traineau") else ["Alors, ça décoiffe ? Lancé à fond, mon traîneau crève n'importe quel mur de neige.", "Si tu t'arrêtes en route, descends et remonte dessus : il repart.", "Au sommet, j'ai ouvert une porte vers la Très Grande Glissade. Huit sauts, et des anneaux jusqu'en bas !"]; if not Etat.fait("troc_t"): l.append("Et si tu trouves douze perles d'ambre, j'ai un pot d'ocre pour toi.")
		"flocon":
			var n := MecaToundra.liberes()
			if n >= 5 and not Etat.fait("merci_flocon"): Etat.faire("merci_flocon"); Etat.vie_max += 1; Etat.vie = Etat.vie_max; Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["Ils sont tous là ! Un, deux, trois… euh, beaucoup !", "Tiens, c'est ma braise porte-bonheur. Elle n'a jamais froid. Comme toi !"]
			elif Etat.fait("merci_flocon"): l = ["Le petit gros là-bas, il s'appelle Pouf. Et l'autre aussi, il s'appelle Pouf."]
			else: l = ["Mes mammoutons sont partis jouer, et le grand souffle les a gelés sur place !", "Il y en a cinq, dans des gros cubes de glace. Avec un feu tout près, ils seront libres. (%d sur 5)" % n]
	return l
