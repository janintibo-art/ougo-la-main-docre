extends RefCounted
# Region 2 : le Marais aux Champilampes. Le fond est a -1.25 : sous l'eau quand elle est haute (-0.45), a pied sec quand elle est basse (-2).
const TOUR := Vector2(62, -54)
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	var r := {
	"nom": "Marais aux Champilampes", "taille": 160.0, "pas": 0.5, "base": -1.25, "houle": 0.22, "eau": -0.45, "eau_basse": -2.0, "depart": Vector3(65, 0, 8), "musique": "marais", "bord": 73.0, "palette": "marais",
	"blancs": [[Vector2(4, -58), 19.0, "lampe_n"], [Vector2(-60, 50), 20.0, "lampe_s"], [Vector2(-65, -16), 17.0, "lampe_o"]],
	"noirs": [[Vector2(9, -46), 17.0, "lampe_n"]],
	"buts": [["lampe_n", "lampe", "#54e8d6"], ["lampe_s", "lampe", "#ff7fbf"], ["lampe_o", "lampe", "#ffd84a"]], "buts_finis": "Les trois brillent ! La gueule de pierre du grand étang s'ouvre.",
	"carte": {"mots": [[V.call(22, 8), "Roseaubourg"], [V.call(-8, 0), "Gueule"], [V.call(66, 8), "Vallée"], [V.call(-1, 36), "Grenouilles"], [V.call(-38, 4), "Ammonite"], [V.call(-44, -54), "Chorale"], [V.call(56, 50), "Griffouilles"], [V.call(62, -54), "Tour"]],
		"buts": [["lampe_n", V.call(3, -61), "#54e8d6"], ["lampe_s", V.call(-59, 50), "#ff7fbf"], ["lampe_o", V.call(-65, -16), "#ffd84a"]]},
	"formes": [
		# les fonds
		["riviere", [V.call(42, -80), V.call(43, -40), V.call(40, -12), V.call(42, 8), V.call(41, 30), V.call(44, 52), V.call(42, 80)], 3.2, -3.4],
		["lac", V.call(-8, 3), 16.0, -3.4], ["lac", V.call(8, -45), 14.5, -3.4], ["lac", V.call(-51.5, -16), 6.0, -3.4], ["lac", V.call(-30, 53), 14.0, -3.4],
		# l'entree, a l'est
		["boite", V.call(76, 8), V.call(6, 18), 6.5], ["plateau", V.call(58, 8), 10.5, 0.0], ["couloir", V.call(60, 8), V.call(71.4, 8), 2.7, 0.0], ["rampe", V.call(50.5, 6.5), 0.0, V.call(45.2, 5.4), -0.76, 2.4], ["rampe", V.call(56, 16), 0.0, V.call(54, 22), -1.25, 1.8],
		# le village et ses ilots
		["plateau", V.call(22, 8), 12.5, 0.0], ["rampe", V.call(12.5, 12.5), 0.0, V.call(5, 14), -1.25, 1.9], ["plateau", V.call(24, -15), 5.5, 0.0], ["plateau", V.call(25, -31), 6.0, 0.0],
		# le grand etang : une chaussee noyee mene a la gueule de pierre
		["plateau", V.call(-8, -3.5), 7.5, 3.0], ["couloir", V.call(7, 14), V.call(-8, 13), 2.3, -1.25], ["couloir", V.call(-8, 13), V.call(-8, 0.5), 2.5, -1.25],
		# la mangrove : le Grand Champilampe du nord et l'ilot secret
		["lac", V.call(3, -62), 11.5, -3.4], ["plateau", V.call(3, -61), 6.5, 3.0], ["plateau", V.call(-5.5, -38.5), 3.2, 0.7],
		# les bassins de l'ouest
		["plateau", V.call(-37, 4), 9.0, 0.0], ["rampe", V.call(-41, -3), 0.0, V.call(-42.5, -9.5), -1.25, 1.8], ["rampe", V.call(-30, 8), 0.0, V.call(-24.5, 12), -1.25, 1.8], ["fosse", V.call(-40.5, -15), 3.6, -1.25],
		["boite", V.call(-67, -14), V.call(10, 21), 8.5], ["fosse", V.call(-65.5, -16), 6.8, 0.55], ["couloir", V.call(-64, -16), V.call(-54.6, -16), 1.9, 0.55], ["couloir", V.call(-37, 18), V.call(-37, 9), 1.7, -1.25],
		# le val des grenouilles
		["plateau", V.call(-1, 36), 8.0, 0.0], ["rampe", V.call(5, 32), 0.0, V.call(10.5, 29), -1.25, 1.8], ["plateau", V.call(-17.5, 42), 4.5, 2.2], ["plateau", V.call(-31, 47.5), 5.2, 2.2], ["plateau", V.call(-31, 61.6), 2.7, 2.8],
		["boite", V.call(-61, 50), V.call(13, 14), 9.5], ["plateau", V.call(-45.5, 49), 3.2, 2.2], ["couloir", V.call(-46, 49), V.call(-56, 49.5), 2.1, 2.2], ["fosse", V.call(-60, 50), 7.6, 2.2],
		# la chorale, la tour, le camp, les trois yeux
		["plateau", V.call(-44, -54), 8.5, 0.0], ["rampe", V.call(-42, -47), 0.0, V.call(-40.5, -40.5), -1.25, 1.8], ["plateau", V.call(-24, -47), 4.5, 0.0],
		["plateau", V.call(62.5, -37.5), 7.8, 0.0], ["plateau", TOUR, 5.0, 6.8], ["plateau", V.call(33, -62), 4.5, 1.6],
		["plateau", V.call(56, 50), 11.0, 0.3], ["rampe", V.call(47, 46), 0.3, V.call(41, 44), -1.25, 2.0], ["plateau", V.call(22, 52), 9.5, 0.0], ["rampe", V.call(22, 44), 0.0, V.call(21, 37.5), -1.25, 1.9],
		["chemin", [V.call(70, 8), V.call(50, 8)], 1.5], ["place", V.call(22, 8), 6.5], ["chemin", [V.call(22, 8), V.call(12.5, 12.5), V.call(5, 14), V.call(-8, 13), V.call(-8, 1)], 1.5], ["chemin", [V.call(22, 8), V.call(24, -2), V.call(24, -15), V.call(25, -31)], 1.2],
		["chemin", [V.call(-37, 4), V.call(-41, -3), V.call(-42.5, -9.5), V.call(-40.5, -15)], 1.2], ["place", V.call(-37, 4), 4.0], ["chemin", [V.call(-24.5, 12), V.call(-37, 17), V.call(-37, 9)], 1.2], ["chemin", [V.call(14, 18), V.call(6, 27), V.call(-1, 36)], 1.3], ["chemin", [V.call(-1, 36), V.call(-9, 39)], 1.1],
		["place", V.call(-44, -54), 5.0], ["place", V.call(56, 50), 6.0], ["place", V.call(22, 52), 5.0], ["chemin", [V.call(34, 8), V.call(50, 8)], 2.6], ["chemin", [V.call(12, 8), V.call(-28, 7)], 2.2],
	],
	"decor": {"saule": 40, "paletuvier": 60, "roseau": 900, "lotus": 70, "nenuphar": 130, "fougere": 120, "lueurs": 420, "champignon": 30, "souche": 16, "rocher": 14, "fleur": 160, "herbe": 2600, "menhir": 3},
	"libre": [[V.call(64, 8), 5.0], [V.call(22, 8), 9.5], [V.call(24, -15), 4.0], [V.call(25, -31), 4.5], [V.call(-8, 6), 10.0], [V.call(3, -61), 6.0], [V.call(8, -45), 14.0], [V.call(-37, 4), 6.0], [V.call(-37, 14), 5.0], [V.call(-51, -16), 8.0], [V.call(-65, -16), 7.0], [V.call(-41, -13), 6.0],
		[V.call(-1, 36), 6.5], [V.call(-17.5, 42), 4.0], [V.call(-31, 47.5), 4.5], [V.call(-31, 61.6), 3.0], [V.call(-45.5, 49), 4.0], [V.call(-59, 50), 7.5], [V.call(-44, -54), 6.5], [V.call(56, 50), 7.0], [V.call(22, 52), 8.0], [TOUR, 9.5], [V.call(33, -62), 3.0], [V.call(-5.5, -38.5), 3.0], [V.call(7, 14), 5.0], [V.call(14, 22), 4.0]],
	"objets": [
		# l'entree : le nenuphar filant
		{"g": "passage", "id": "retour_vallee", "p": V.call(71, 8), "a": -PI / 2, "vers": "vallee", "mains": 0, "entrer": "Retourner dans la Vallée des Fougères", "arrive": Vector3(-66.5, 0, -21), "cap": PI / 2},
		{"g": "source", "id": "filant", "p": V.call(46.6, 5.2), "a": -PI / 2},
		{"g": "panneau", "p": V.call(52.5, 12), "a": 0.9, "txt": ["Ici, la terre finit. Le marais commence.", "Le nénuphar filant part tout droit, là où regardait celui qui l'a peint. Il s'arrête à la rive."]},
		{"g": "decor", "m": "lanterne", "p": V.call(60, 11.6), "a": 2.2, "r": 0.15, "lum": "#7ff5e4", "lum_y": 2.1}, {"g": "decor", "m": "lanterne", "p": V.call(50, 3.5), "a": -0.4, "r": 0.15, "lum": "#7ff5e4", "lum_y": 2.1}, {"g": "ambre", "p": V.call(60, 2)},
		# Roseaubourg
		{"g": "decor", "m": "pilotis", "p": V.call(14.5, 2.5), "a": 0.9, "r": 2.1, "lum": "#8ffbe8"}, {"g": "decor", "m": "pilotis", "p": V.call(29.5, 1.6), "a": -0.8, "r": 2.1, "lum": "#ffd08a"}, {"g": "decor", "m": "pilotis", "p": V.call(29, 16.5), "a": -2.4, "r": 2.1, "lum": "#8ffbe8"}, {"g": "decor", "m": "pilotis", "p": V.call(16, 18.2), "a": 2.8, "r": 2.1, "lum": "#ff9ad8"},
		{"g": "source", "id": "feu", "p": V.call(21.5, 9)}, {"g": "decor", "m": "lanterne", "p": V.call(25.5, -0.6), "a": 0.4, "r": 0.15, "lum": "#7ff5e4", "lum_y": 2.1}, {"g": "decor", "m": "lanterne", "p": V.call(12.8, 9.2), "a": 1.9, "r": 0.15, "lum": "#7ff5e4", "lum_y": 2.1},
		{"g": "decor", "m": "ponton", "p": V.call(35.2, 8), "a": PI / 2, "h": 0.02, "r": 0.0, "b": Vector3(1.8, 0.24, 4.0)}, {"g": "decor", "m": "ponton", "p": V.call(24, -5.8), "a": 0.0, "h": 0.02, "r": 0.0, "b": Vector3(1.8, 0.24, 4.0)}, {"g": "decor", "m": "ponton", "p": V.call(12.6, 20.6), "a": -0.7, "h": 0.02, "r": 0.0, "b": Vector3(1.8, 0.24, 4.0)},
		{"g": "pnj", "m": "goutte", "nom": "Tata Goutte", "p": V.call(23.8, 11), "a": 0.4, "id": "goutte"}, {"g": "pnj", "m": "roselin", "nom": "Papi Roselin", "p": V.call(31.4, 9.6), "a": 1.3, "id": "roselin"}, {"g": "pnj", "m": "floc", "nom": "Floc", "p": V.call(3.2, 38.5), "a": -0.6, "id": "floc", "s": 0.78},
		{"g": "ammonite", "id": "am_village", "p": V.call(14.4, 12.2), "a": -0.6, "cond": ["lampe_o"], "sans": ["Fff… Rien. Cette coquille est endormie.", "Tata Goutte dit qu'elle attend la lumière de l'ouest."]},
		{"g": "ambre", "p": V.call(29.5, 5.6)}, {"g": "rainette", "id": "rainette_1", "p": V.call(12.6, 5.4)},
		# la mangrove : la luciole ouvre les dormeurs
		{"g": "source", "id": "luciole", "p": V.call(25.5, -32.5)}, {"g": "decor", "m": "souche", "p": V.call(28.5, -34), "a": 0.4, "r": 0.9}, {"g": "rainette", "id": "rainette_2", "p": V.call(21.8, -17.5)},
		{"g": "panneau", "p": V.call(22.2, -29.2), "a": 0.8, "txt": ["Les dormeurs sont des champignons timides : ils ne s'ouvrent qu'à la lumière.", "Et les Grimouches ? Elles détestent la lumière. Garde une luciole près de toi."]},
		{"g": "camp", "id": "grim_n", "m": "grimouche", "p": V.call(8, -46), "n": 3, "r": 13.0},
		{"g": "oeuf", "id": "oeuf_ilot", "don": "vie", "p": V.call(-6, -38.5), "a": 1.4}, {"g": "lampe", "id": "lampe_n", "p": V.call(2.6, -62.5), "a": 0.2, "c": "#54e8d6"}, {"g": "ambre", "p": V.call(24, -13.6)},
		# les bassins : la premiere ammonite, la dalle au fond, la porte du quai
		{"g": "ammonite", "id": "am_ouest", "p": V.call(-37.5, 2.2), "a": 0.3}, {"g": "panneau", "p": V.call(-33, 1.4), "a": 0.7, "txt": ["Souffle dans la grande coquille : l'eau du marais descend. Souffle encore : elle remonte.", "En bas, on pèse sur la dalle. En haut, on vogue jusqu'au quai."]},
		{"g": "dalle", "id": "dalle_fond", "p": V.call(-40.5, -15)}, {"g": "porte", "id": "porte_quai", "cond": ["dalle_fond"], "p": V.call(-58.8, -16), "a": PI / 2}, {"g": "lampe", "id": "lampe_o", "p": V.call(-67, -16), "a": PI / 2, "c": "#ffd84a"},
		{"g": "oeuf", "id": "oeuf_vase", "don": "ocre", "p": V.call(-37, 9.4), "a": 0.0}, {"g": "rainette", "id": "rainette_3", "p": V.call(-43.5, 8)}, {"g": "ambre", "p": V.call(-30.5, -0.6)}, {"g": "ambre", "p": V.call(-62, -11.5)},
		# le val des grenouilles
		{"g": "source", "id": "grenouille", "p": V.call(-4.4, 34.6), "a": -1.2}, {"g": "panneau", "p": V.call(-3, 41.4), "a": 0.5, "txt": ["Peins la grenouille, puis saute-lui sur le dos : hop, neuf pas plus loin !", "Un rond jaune montre où l'on retombe. Elle lance aussi les pierres."]},
		{"g": "dalle", "id": "dalle_pilier", "p": V.call(-31, 61.4)}, {"g": "porte", "id": "porte_sud", "cond": ["dalle_pilier"], "p": V.call(-49.8, 49.2), "a": PI / 2}, {"g": "lampe", "id": "lampe_s", "p": V.call(-61.5, 50), "a": PI / 2, "c": "#ff7fbf"},
		{"g": "panneau", "p": V.call(-32.6, 44.6), "a": 0.5, "txt": ["Une dalle attend sur le pilier du sud. Trop loin pour un saut, trop haut pour un rondin.", "Et si la grenouille lançait une pierre ?"]}, {"g": "ambre", "p": V.call(-17.5, 42)}, {"g": "ambre", "p": V.call(-56, 55)},
		# la chorale
		{"g": "chorale", "id": "chorale", "p": V.call(-44, -54.5)}, {"g": "oeuf", "id": "oeuf_chorale", "don": "vie", "p": V.call(-44, -53.4), "a": 0.0, "cond": ["chorale"]}, {"g": "rainette", "id": "rainette_4", "p": V.call(-49.6, -57)}, {"g": "ambre", "p": V.call(-24, -47)},
		{"g": "panneau", "p": V.call(-39, -50.6), "a": -0.5, "txt": ["Quatre chanteuses de pierre. Touche-en une : elles chantent leur air.", "Refais-le sans te tromper."]},
		# la tour, le camp, les trois yeux
		{"g": "oeuf", "id": "oeuf_tour", "don": "ocre", "p": V.call(62, -55.5), "a": 0.0}, {"g": "oeuf", "id": "oeuf_loin", "don": "ambres", "p": V.call(33, -62.5), "a": 0.8}, {"g": "panneau", "p": V.call(65.5, -33), "a": -0.6, "txt": ["Un escalier de dormeurs entoure la tour. Sans lumière, il reste fermé.", "De tout en haut, un Ptéroplume irait loin vers l'ouest…"]},
		{"g": "camp", "id": "camp_m", "p": V.call(57, 51), "n": 4, "r": 11.0}, {"g": "oeuf", "id": "oeuf_camp", "don": "ambres", "p": V.call(57, 51), "cond": ["camp_m"]}, {"g": "rainette", "id": "rainette_5", "p": V.call(63.5, 56)}, {"g": "decor", "m": "cotes", "p": V.call(60, 44), "a": 0.7, "r": 0.0},
		{"g": "oeil", "id": "oy1", "fait": "yeux_m", "p": V.call(15.5, 49), "a": 0.8}, {"g": "oeil", "id": "oy2", "fait": "yeux_m", "p": V.call(28.5, 49), "a": -0.8}, {"g": "oeil", "id": "oy3", "fait": "yeux_m", "p": V.call(22, 59), "a": PI},
		{"g": "oeuf", "id": "oeuf_yeux", "don": "ocre", "p": V.call(22, 52), "cond": ["oy1", "oy2", "oy3"]}, {"g": "panneau", "p": V.call(24.5, 45.6), "a": 0.1, "txt": ["Trois yeux dorment. Il faut les éclairer tous les trois en même temps.", "Champilampe, feu, luciole : toute lumière est bonne."]},
		{"g": "voyage", "id": "marais_village", "p": V.call(18.6, 15.8), "a": 0.7}, {"g": "voyage", "id": "marais_ouest", "p": V.call(-33.4, 8.8), "a": 3.1},
		{"g": "ambre", "p": V.call(-14, 13)}, {"g": "ambre", "p": V.call(8, 27)}, {"g": "ambre", "p": V.call(41, 44)}, {"g": "ambre", "p": V.call(62, -34)}, {"g": "ambre", "p": V.call(-24, 12)},
		# la gueule de pierre
		{"g": "decor", "m": "gueule", "p": V.call(-8, -1.6), "a": 0.0, "h": -1.25, "r": 0.0}, {"g": "passage", "id": "gueule", "p": V.call(-8, -0.6), "a": 0.0, "s": 1.0, "fond": 2.6, "vers": "ventre", "mains": 0, "cond": ["lampe_n", "lampe_s", "lampe_o"], "entrer": "Entrer dans le Ventre du Marais", "noye": ["Le bas de la porte est sous l'eau.", "Il faut faire descendre le marais. L'ammonite de Roseaubourg est réveillée !"], "sans": ["La grande gueule reste fermée. Elle attend que le marais se rallume.", "Il faut réveiller les trois Grands Champilampes : au nord, au sud et à l'ouest."]},
	]}
	for e in [[18.6, -36.6, 0.05], [15.4, -39.0, 0.35], [12.0, -41.2, 0.7], [9.6, -44.2, 1.05], [7.6, -47.6, 1.45], [5.8, -51.0, 1.85], [4.6, -53.4, 2.2], [8.6, -39.6, 0.75], [4.9, -39.0, 0.75], [1.2, -39.2, 0.75]]: r.objets.append({"g": "dormeur", "p": Vector2(e[0], e[1]), "h": e[2]})
	for i in 7: var a := 0.45 - i * 0.50; r.objets.append({"g": "dormeur", "p": TOUR + Vector2(sin(a), cos(a)) * 7.2, "h": 0.8 + i * 0.95})
	return r

static func lampes() -> int: return int(Etat.fait("lampe_n")) + int(Etat.fait("lampe_s")) + int(Etat.fait("lampe_o"))
static func objectif(m: Monde) -> String:
	if Etat.fait("salamandre"): return "Le marais brille de nouveau. Il reste des trésors à trouver !" if Etat.fait("cerf") else ("Le marais brille ! La forêt t'attend, à l'est de la Vallée" if Etat.fait("vu_foret") else "Le marais brille ! Une porte s'est ouverte à l'est de la Vallée")
	if not Etat.connus.has("filant") and m.heros.global_position.x > 44: return "Touche le grand nénuphar, au bord de l'eau"
	if not Etat.fait("vu_goutte"): return "Va parler à Tata Goutte, à Roseaubourg"
	if lampes() < 3: return "Réveille les trois Grands Champilampes (%d sur 3)" % lampes()
	return "Entre dans la gueule de pierre du grand étang" if m.basse else "Souffle dans une ammonite pour faire baisser l'eau"

static func parler(_m: Monde, x: Mecanisme) -> Array:
	var l: Array = []
	match x.id:
		"goutte":
			if Etat.fait("salamandre"): l = ["Tu entends ? Les grenouilles rechantent. La Salamandre est revenue.", "Tu seras toujours chez toi à Roseaubourg, Ougo."]
			elif not Etat.fait("vu_goutte"): Etat.faire("vu_goutte"); l = ["Un visiteur ! Avec une main d'ocre, en plus. Je suis Tata Goutte.", "Le Blanc a endormi nos trois Grands Champilampes : au nord, à l'ouest et au sud. Depuis, le marais a froid.", "Réveille-les avec ta main. Alors la gueule de pierre du grand étang s'ouvrira.", "Mais elle est sous l'eau ! À l'ouest, une grande ammonite fait descendre le marais quand on souffle dedans."]
			elif lampes() < 3:
				l = ["Plus qu'un Grand Champilampe à réveiller !" if lampes() == 2 else "Il reste %d Grands Champilampes à réveiller." % (3 - lampes())]
				if not Etat.fait("lampe_n"): l.append("Au nord, il fait noir. Touche la luciole des petits îlots, puis peins-la : elle te suivra, et les dormeurs s'ouvriront.")
				elif not Etat.fait("lampe_s"): l.append("Au sud, demande à Floc. Ses grenouilles sautent mieux que nous.")
				else: l.append("À l'ouest, il faut l'eau basse, puis l'eau haute. La dalle est au fond du bassin.")
			else: l = ["Les trois brillent ! Notre ammonite s'est réveillée, là, tout près.", "Souffle dedans : l'eau baissera, et la chaussée mènera droit à la gueule de pierre."]
		"roselin":
			if Etat.ambres >= 10 and not Etat.fait("troc_m"): Etat.ambres -= 10; Etat.vie_max += 1; Etat.vie = Etat.vie_max; Etat.faire("troc_m"); Sons.jouer("gagne", x.global_position); l = ["Dix perles d'ambre ! De quoi appâter mille poissons.", "Tiens, cette flamme brûle même sous la pluie. Elle est à toi."]
			else: l = ["Le nénuphar filant, c'est ma barque. Il va tout droit, alors vise bien avant de peindre.", "Pour tourner ? Peins-en un autre à côté et change de bord."]; if not Etat.fait("troc_m"): l.append("Et si tu trouves dix perles d'ambre, reviens me voir.")
		"floc":
			var n := 0; for f in Etat.faits: n += int(str(f).begins_with("rainette_"))
			if n >= 5 and not Etat.fait("merci_floc"): Etat.faire("merci_floc"); Etat.ocre_max += 1; Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["Mes cinq rainettes ! Elles sont toutes là !", "Tiens, j'ai trouvé ce pot d'ocre au fond d'une mare. Il est pour toi."]
			elif Etat.fait("merci_floc"): l = ["Croâ ! Ça veut dire merci."]
			else: l = ["Croâ ! Pardon, je parle grenouille.", "La grenouille ressort lance neuf pas devant elle. Toi, une pierre, un tambour… Pas un rondin, ça glisse !", "J'ai perdu mes cinq rainettes roses dans le marais. Tu les as vues ? (%d sur 5)" % n]
	return l
