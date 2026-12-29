extends RefCounted
# Region 9 : le Plateau des Geants. « L'eclair va droit. Le miroir le tourne. La pierre d'orage le garde. Et a chaque coup de tonnerre, les menhirs font un pas. »
const CAILLOUX := ["pg_caillou_1", "pg_caillou_2", "pg_caillou_3"]
static func cailloux() -> int: return CAILLOUX.filter(func(f: String) -> bool: return Etat.fait(f)).size()
static func case_(i: int, k: int) -> Vector2: return Vector2(38.75 + 1.5 * i, -49.25 + 1.5 * k)   # le Rang d'Oignons : huit cases sur huit, une par pas de menhir
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Plateau des Géants", "taille": 160.0, "pas": 0.5, "base": 0.0, "houle": 0.5, "eau": -3.0, "depart": Vector3(0, 0, 64), "musique": "plateau", "musique_fin": "plateau_fin", "bord": 73.0, "palette": "plateau",
	"blancs": [[V.call(0, -14), 17.0, "geants"], [V.call(-47, 22), 7.0, "pg_caillou_1"], [V.call(57, 14), 7.0, "pg_caillou_2"], [V.call(-35, -45), 7.0, "pg_caillou_3"]],
	"buts": [["pg_caillou_1", "caillou", "#ffb45a"], ["pg_caillou_2", "caillou", "#6fd8f0"], ["pg_caillou_3", "caillou", "#c79aff"]], "buts_finis": "Les trois Géants ont baissé les yeux vers toi. Au nord, une gorge gronde.",
	"carte": {"mots": [[V.call(0, 69), "Vallée"], [V.call(6, 34), "Grondeville"], [V.call(-44, 30), "Champ des Marcheurs"], [V.call(48, 38), "Cour des Miroirs"], [V.call(-38, -60), "Marmite d'Orage"], [V.call(44, -34), "Rang d'Oignons"], [V.call(0, -14), "Les Trois Géants"], [V.call(3, -69), "Gorge"]],
		"buts": [["pg_caillou_1", V.call(-47, 22), "#ffb45a"], ["pg_caillou_2", V.call(57, 14), "#6fd8f0"], ["pg_caillou_3", V.call(-35, -45), "#c79aff"]]},
	"formes": [
		["boite", V.call(0, 77), V.call(9, 6.5), 6.5], ["couloir", V.call(0, 62), V.call(0, 69.4), 2.6, 0.0],
		# les hautes tables de roche, et les allees entre elles
		["boite", V.call(-24, 44), V.call(9, 7), 5.0], ["boite", V.call(30, 49), V.call(10, 6), 5.5], ["boite", V.call(-66, 2), V.call(8, 30), 6.5], ["boite", V.call(69, 0), V.call(7, 34), 6.0], ["boite", V.call(-10, -50), V.call(6, 14), 6.0], ["boite", V.call(16, -50), V.call(6, 14), 6.0], ["boite", V.call(0, -77), V.call(80, 6), 8.0],
		["boite", V.call(-54, 58), V.call(14, 6), 3.4], ["boite", V.call(-50, 63), V.call(9, 5), 6.0], ["boite", V.call(58, 60), V.call(10, 8), 4.4], ["boite", V.call(24, -16), V.call(4, 7), 2.6], ["boite", V.call(-22, 4), V.call(3.4, 6), 2.2], ["couloir", V.call(3, -40), V.call(3, -69.9), 2.8, 0.0],
		["plateau", V.call(0, -14), 13.0, 1.2], ["rampe", V.call(0, 2), 0.0, V.call(0, -5), 1.2, 2.6],
		# le Champ des Marcheurs : le couloir de la dalle dure, et le sillon a deux coudes
		["fosse", V.call(-44, 14), 14.0, 0.0], ["aire", V.call(-43, 2), V.call(14, 9), 0.0], ["aire", V.call(-62, 17), V.call(6.5, 2.0), 0.0],
		["aire", V.call(-39, 6), V.call(4.5, 1.5), -1.0], ["aire", V.call(-42, 2.25), V.call(1.5, 5.25), -1.0], ["aire", V.call(-45.75, -1.5), V.call(5.25, 1.5), -1.0],
		# la Cour des Miroirs, et son rocher tout droit
		["aire", V.call(47, 18), V.call(13.5, 18.5), 0.0], ["aire", V.call(44, 28), V.call(5, 1.2), 3.0],
		# la Marmite d'Orage : la rampe, et la niche derriere le totem
		["fosse", V.call(-36, -42), 15.0, -1.6], ["rampe", V.call(-22, -28), 0.0, V.call(-29.5, -35.5), -1.6, 2.6], ["aire", V.call(-52.5, -36), V.call(4.5, 1.7), -1.6],
		# le Rang d'Oignons
		["aire", V.call(44, -44), V.call(9, 9), 0.0], ["aire", V.call(44, -44), V.call(6.3, 6.3), -1.0],
		["place", V.call(6, 34), 8.0], ["chemin", [V.call(0, 70), V.call(2, 48), V.call(6, 34)], 1.5], ["chemin", [V.call(6, 34), V.call(-20, 26), V.call(-46, 18), V.call(-57, 17)], 1.3], ["chemin", [V.call(6, 34), V.call(24, 26), V.call(35, 18)], 1.3], ["chemin", [V.call(6, 34), V.call(2, 14), V.call(0, 0)], 1.3], ["chemin", [V.call(1, 8), V.call(-16, -8), V.call(-21, -26)], 1.3], ["chemin", [V.call(1, 8), V.call(20, -4), V.call(34, -20), V.call(43, -34)], 1.3], ["chemin", [V.call(12, -22), V.call(4, -34), V.call(3, -66)], 1.3],
	],
	"decor": {"menhir": 34, "rocher": 26, "herbe": 5200, "fleur": 260, "fougere": 90, "champignon": 40},
	"libre": [[V.call(0, 60), 6.0], [V.call(6, 34), 11.0], [V.call(-44, 12), 17.0], [V.call(-62, 17), 7.0], [V.call(47, 8), 15.0], [V.call(47, 26), 15.0], [V.call(-36, -42), 16.0], [V.call(-54, -36), 5.0], [V.call(-23, -28), 6.0], [V.call(44, -44), 10.5], [V.call(0, -14), 15.0], [V.call(3, -60), 5.0]],
	"objets": [
		{"g": "panneau", "p": V.call(-3.4, 62.6), "a": 0.4, "txt": ["Compte entre deux coups de tonnerre.", "Un, deux, trois. Au troisième, quelque chose bouge. Si c'est toi, c'est normal."]}, {"g": "ambre", "p": V.call(4.6, 63)}, {"g": "ambre", "p": V.call(-12, 54)},
		# Grondeville
		{"g": "voyage", "id": "pg_village", "p": V.call(-1.6, 36.4), "a": 1.2}, {"g": "pnj", "m": "grondin", "nom": "Papi Grondin", "p": V.call(8.6, 38.2), "a": PI, "id": "pg_grondin"}, {"g": "pnj", "m": "caillette", "nom": "Caillette", "p": V.call(12.0, 31.4), "a": -1.2, "id": "pg_caillette", "s": 0.80}, {"g": "pnj", "m": "tempo", "nom": "Tonton Tempo", "p": V.call(2.8, 28.6), "a": 0.4, "id": "pg_tempo"},
		{"g": "decor", "m": "huttedolmen", "p": V.call(14.4, 37.4), "a": -1.9, "r": 1.9, "lum": "#ffc26a", "lum_y": 1.4}, {"g": "decor", "m": "huttedolmen", "p": V.call(4.0, 42.4), "a": 2.9, "r": 1.9, "lum": "#ffc26a", "lum_y": 1.4}, {"g": "decor", "m": "huttedolmen", "p": V.call(-3.8, 29.4), "a": 1.0, "r": 1.9}, {"g": "source", "id": "feu", "p": V.call(6, 34)}, {"g": "ambre", "p": V.call(16.8, 41)}, {"g": "ambre", "p": V.call(-6.2, 32.4)},
		# 1. le premier pas : une haie, puis une dalle bien trop dure pour Ougo
		{"g": "source", "id": "marcheur", "p": V.call(-38, 21.4), "a": -1.2}, {"g": "haie", "id": "pg_haie", "p": V.call(-56.8, 17), "a": PI / 2}, {"g": "dalle", "id": "pg_pas", "fait": "pg_pas", "p": V.call(-65.6, 17), "poids": 3}, {"g": "panneau", "p": V.call(-52.6, 21.2), "a": 2.2, "txt": ["Les ronces de pierre n'ouvrent à personne.", "Lui, il ne demande pas. Il attend le tonnerre, et il fait un pas."]}, {"g": "ambre", "p": V.call(-62, 18.2)},
		# 2. le sillon : un vieux menhir qui marche tout droit, et deux coudes
		{"g": "marcheur", "id": "pg_vieux", "p": V.call(-36, 6), "a": -PI / 2}, {"g": "dalle", "id": "pg_tour", "fait": "pg_tour", "p": V.call(-49.5, -1.5), "poids": 3}, {"g": "panneau", "p": V.call(-34.8, 9.6), "a": 0.5, "txt": ["Ce vieux menhir cherche sa dalle depuis cent ans.", "Il marche très bien. C'est tourner qu'il ne sait pas. Une petite tape, et il vire à droite."]}, {"g": "ambre", "p": V.call(-52.6, 2.4)},
		{"g": "caillou", "id": "pg_caillou_1", "p": V.call(-47, 22), "a": 0.6, "c": "#ffb45a", "nom": "Le Caillou du Premier Géant", "cond": ["pg_pas", "pg_tour"], "fils": [Vector3(-57, 2.9, 17), Vector3(-48, 0.4, 0.6)]},
		# 3. un coin
		{"g": "source", "id": "miroir", "p": V.call(37.6, 13.4), "a": -0.8}, {"g": "totemorage", "id": "pg_t1", "p": V.call(38, 6), "a": PI / 2}, {"g": "oeilorage", "id": "pg_oeil_1", "garde": true, "p": V.call(49, 18), "a": PI}, {"g": "panneau", "p": V.call(41.4, 2.6), "a": 0.3, "txt": ["L'éclair va droit. Il n'a jamais appris autre chose.", "Montre-lui un miroir, il croira que c'est par là."]}, {"g": "ambre", "p": V.call(58, 3)},
		# 4. deux coins : le rocher est entre l'eclair et l'oeil
		{"g": "totemorage", "id": "pg_t2", "p": V.call(37.4, 32.6), "a": PI / 2}, {"g": "oeilorage", "id": "pg_oeil_2", "garde": true, "p": V.call(42, 23.6), "a": PI / 2}, {"g": "panneau", "p": V.call(50.6, 35.4), "a": 2.8, "txt": ["Un miroir tourne l'éclair à droite.", "Le même miroir, peint de côté, le tourne à gauche. Deux miroirs font le tour d'un rocher."]}, {"g": "ambre", "p": V.call(38.4, 28.6)},
		{"g": "caillou", "id": "pg_caillou_2", "p": V.call(57, 14), "a": -1.2, "c": "#6fd8f0", "nom": "Le Caillou du Deuxième Géant", "cond": ["pg_oeil_1", "pg_oeil_2"], "fils": [Vector3(49, 1.9, 18), Vector3(42, 1.9, 23.6)]},
		# 5. le garde-eclair : l'oeil est dans le dos du totem
		{"g": "source", "id": "orage", "p": V.call(-25.6, -25.4), "a": 0.4}, {"g": "totemorage", "id": "pg_t3", "p": V.call(-47.5, -36), "a": PI / 2}, {"g": "oeilorage", "id": "pg_oeil_3", "garde": true, "p": V.call(-55.6, -36), "a": PI / 2}, {"g": "panneau", "p": V.call(-19.6, -30.6), "a": -0.6, "txt": ["La pierre d'orage garde l'éclair un petit moment. Puis elle oublie.", "Elle le raconte aussi à ses voisines, si elles sont tout près."]}, {"g": "ambre", "p": V.call(-24.6, -45)},
		# 6. deux yeux d'un coup, un seul totem
		{"g": "oeilorage", "id": "pg_oeil_4", "p": V.call(-43, -52), "a": 0.0}, {"g": "oeilorage", "id": "pg_oeil_5", "p": V.call(-37, -31.9), "a": PI}, {"g": "accord", "id": "pg_accord", "p": V.call(-40, -42), "cond": ["pg_oeil_4", "pg_oeil_5"]}, {"g": "panneau", "p": V.call(-33.6, -51.6), "a": 0.4, "txt": ["Deux yeux, un seul totem. Ils veulent s'ouvrir ensemble.", "Pendant que l'un regarde l'éclair, l'autre peut regarder un souvenir."]},
		{"g": "caillou", "id": "pg_caillou_3", "p": V.call(-35, -45), "a": 0.4, "c": "#c79aff", "nom": "Le Caillou du Troisième Géant", "cond": ["pg_oeil_3", "pg_accord"], "fils": [Vector3(-55, 0.3, -36), Vector3(-39, 0.3, -34)]}, {"g": "ambre", "p": V.call(-47, -47)},
		# 7. le Rang d'Oignons : trois menhirs, trois dalles, un seul ordre poli
		{"g": "marcheur", "id": "pg_oignon_1", "p": case_(0, 3), "a": -PI / 2}, {"g": "marcheur", "id": "pg_oignon_2", "p": case_(2, 7), "a": 0.0}, {"g": "marcheur", "id": "pg_oignon_3", "p": case_(6, 5), "a": PI / 2}, {"g": "dalle", "id": "pg_rang_1", "p": case_(7, 0), "poids": 3, "s": 0.72}, {"g": "dalle", "id": "pg_rang_2", "p": case_(6, 0), "poids": 3, "s": 0.72}, {"g": "dalle", "id": "pg_rang_3", "p": case_(5, 0), "poids": 3, "s": 0.72},
		{"g": "accord", "id": "pg_rang", "p": V.call(44, -44), "cond": ["pg_rang_1", "pg_rang_2", "pg_rang_3"]}, {"g": "oeuf", "id": "pg_oeuf_rang", "don": "ocre", "p": V.call(47, -36), "a": 0.0, "cond": ["pg_rang"]}, {"g": "panneau", "p": V.call(40.4, -36.2), "a": 0.2, "txt": ["Trois dalles, trois menhirs. En rang d'oignons !", "Le premier arrivé garde le mur. Les autres se serrent poliment derrière."]}, {"g": "ambre", "p": V.call(52, -52)},
		# 8. cinq petits cailloux sans geant
		{"g": "cailloutin", "id": "pg_petit_1", "p": V.call(-13, 60), "a": 0.8}, {"g": "cailloutin", "id": "pg_petit_2", "p": V.call(-22, 14.6), "a": 0.8}, {"g": "cailloutin", "id": "pg_petit_3", "p": V.call(27.6, -26), "a": -0.6}, {"g": "cailloutin", "id": "pg_petit_4", "p": V.call(57.6, 33.6), "a": -2.0}, {"g": "cailloutin", "id": "pg_petit_5", "p": V.call(-28, -53), "a": -0.6},
		# les Trois Geants, sous leur morceau de ciel
		{"g": "boss", "id": "geants", "p": V.call(0, -14)}, {"g": "totemorage", "id": "pg_t4", "p": V.call(0, -25.4), "a": 0.0, "cond": ["to_porteur_3"]}, {"g": "panneau", "p": V.call(-4.6, 3.4), "a": 0.4, "txt": ["Ici, on lève la tête. On ne crie pas. On ne chatouille pas.", "Trois dalles, trois places. Avant, il y avait du monde dessus."]},
		{"g": "voyage", "id": "pg_nord", "p": V.call(-0.4, -61.0), "a": 0.6}, {"g": "ambre", "p": V.call(-9.6, -20)}, {"g": "ambre", "p": V.call(3, -58)},
		# la gorge, et le retour
		{"g": "passage", "id": "pg_gorge", "p": V.call(3, -71.5), "a": 0.0, "vers": "tonnerre", "mains": 0, "cond": CAILLOUX, "entrer": "Descendre dans la Gorge du Tonnerre", "arrive": Vector3(0, 0.2, 50), "cap": PI, "sans": ["Trois creux dans la pierre, ronds comme des cailloux.", "Et derrière, quelqu'un ronfle. Trois quelqu'uns."]}, {"g": "panneau", "p": V.call(6.4, -62.6), "a": -0.4, "txt": ["Gorge du Tonnerre. Chambres au calme.", "Prière de ne pas réveiller. Sauf si c'est important."]},
		{"g": "passage", "id": "pg_retour", "p": V.call(0, 71), "a": PI, "vers": "vallee", "mains": 0, "entrer": "Retourner dans la Vallée des Fougères", "arrive": Vector3(40, 0, -66), "cap": 0.0},
	]}
static func objectif(m: Monde) -> String:
	var n := cailloux()
	if Etat.fait("geants"): return "Les Géants se reposent. Il reste des trésors à trouver !"
	if Etat.fait("to_porteur_3"): return m.boss.conseil() if Vector2(m.heros.global_position.x, m.heros.global_position.z + 14.0).length() < 24.0 else "Rejoins les Trois Géants, au milieu du plateau (%d sur 3)" % m.boss.combien()
	if n >= 3: return "Va voir la gorge qui gronde, au nord"
	if not Etat.fait("pg_vu_grondin"): return "Parle à Papi Grondin, à Grondeville"
	return "Trouve les trois cailloux des Géants (%d sur 3)" % n
static func gardien_soigne(m: Monde) -> void:
	m.plus_tard(3.2, func() -> void: m.hud.parler("Les Trois Géants", ["Ouf.", "On n'était pas en colère, tu sais. On n'avait juste plus de bras pour faire coucou.", "On croyait que si on lâchait, tout tombait. Personne ne nous avait dit qu'on pouvait demander de l'aide.", "Coucou, petit."]))
static func parler(_m: Monde, x: Mecanisme) -> Array:
	var l: Array = []; var n := cailloux()
	match x.id:
		"pg_grondin":
			if Etat.ambres >= 20 and not Etat.fait("pg_troc") and Etat.fait("pg_vu_grondin"): Etat.ambres -= 20; Etat.ocre_max += 1; Etat.faire("pg_troc"); Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["VINGT PERLES D'AMBRE ? Oh. Vingt perles d'ambre. Pardon, je crie, c'est les cailloux.", "Tiens, un pot d'ocre."]
			elif not Etat.fait("pg_vu_grondin"): Etat.faire("pg_vu_grondin"); l = ["QUOI ? Parle plus fort ! J'ai des cailloux dans les oreilles. Exprès.", "Tu vois ces trois grands-là ? Ils sont fâchés. Depuis que le ciel a blanchi, ils lèvent les poings et ça tonne.", "Chacun a perdu son caillou. Un Géant sans caillou, c'est comme moi sans moustache. Rapporte-les, ils se calmeront peut-être."]
			elif Etat.fait("geants"): l = ["Ils m'ont fait coucou ! Avec la main ! J'ai failli m'envoler.", "Trois cents ans qu'on se plaignait du bruit. On aurait pu demander si ça allait."]
			elif Etat.fait("to_porteur_3"): l = ["Les Porteurs ! Mon grand-père en parlait. Il disait qu'ils étaient partis faire la sieste.", "Le premier marche tout seul. Les autres, un éclair dans le dos et ça repart. Et pour tourner, une tape."]
			elif n >= 3: l = ["Les trois cailloux ! Ils t'ont regardé. Je l'ai VU.", "Dis… de près, ils n'ont pas l'air fâchés. Ils ont l'air fatigués."]
			else:
				l = ["Les menhirs, c'est simple. Un coup de tonnerre, un pas. Jamais deux."]
				if not Etat.fait("pg_caillou_1"): l.append("À l'ouest, le Champ des Marcheurs. " + ("Le vieux du sillon ne sait pas tourner. Donne-lui une tape quand il est au bout." if Etat.fait("pg_pas") else "Peins un menhir face à la haie de pierre. Et laisse-le faire."))
				elif not Etat.fait("pg_caillou_2"): l.append("À l'est, la Cour des Miroirs. " + ("Pour faire le tour du rocher, il te faut deux miroirs." if Etat.fait("pg_oeil_1") else "Mets un miroir sur le chemin de l'éclair, en face de l'œil."))
				elif not Etat.fait("pg_caillou_3"): l.append("Au nord-ouest, la Marmite. " + ("Remplis d'abord les pierres d'orage. Le miroir, après." if Etat.fait("pg_oeil_3") else "Il y a un œil derrière le totem. Emmène-lui un peu d'éclair, de pierre en pierre."))
			if not Etat.fait("pg_troc") and Etat.ambres < 20: l.append("Et si tu trouves vingt perles d'ambre, je fais un troc. UN TROC !")
		"pg_caillette":
			var c := range(1, 6).filter(func(i: int) -> bool: return Etat.fait("pg_petit_%d" % i)).size()
			if c >= 5 and not Etat.fait("pg_merci_caillette"): Etat.faire("pg_merci_caillette"); Etat.vie_max += 1; Etat.vie = Etat.vie_max; Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["Cinq ! Je les ai tous nommés Pierre. C'est plus simple.", "Tiens, une flamme. Les cailloux, ça n'a jamais froid."]
			elif Etat.fait("pg_merci_caillette"): l = ["Ils dorment tous ensemble. Pierre ronfle. L'autre Pierre aussi."]
			else: l = ["J'adopte les cailloux qui ont perdu leur Géant. J'ai une poche pour ça.", "Il y en a cinq qui se cachent sur le plateau. Ils ont peur du tonnerre. (%d sur 5)" % c]
		"pg_tempo": l = [["Un… deux… trois… BOUM. Tu vois ? Toujours à l'heure.", "Le ciel est mon meilleur élève."], ["Pour tourner un menhir, attends qu'il ait fini son pas.", "On ne parle pas à quelqu'un qui a la bouche pleine. Lui, c'est le pied."], ["Les Géants ne tapent pas du poing, tu sais. J'ai bien écouté.", "Ce n'est pas leur rythme. Eux, ils tremblent."]][int(x.t) % 3]
	return l
