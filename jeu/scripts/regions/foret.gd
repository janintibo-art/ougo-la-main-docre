extends RefCounted
# Region 3 : la Foret des Arbres-Dragons. Deux ravins la coupent ; tout se joue en hauteur : terrasses a 7,50 m, aiguilles, souche geante.
const A := Vector2(-22, 8); const B := Vector2(-4, 6); const C := Vector2(-14, 22.5); const MERE := Vector2(34, -44); const SOUCHE := Vector2(6, 58)
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	var r := {
	"nom": "Forêt des Arbres-Dragons", "taille": 160.0, "pas": 0.5, "base": 0.0, "houle": 0.35, "eau": -3.2, "depart": Vector3(-64, 0, 14), "musique": "foret", "bord": 73.0, "dense": true, "palette": "foret",
	"blancs": [[Vector2(-27, -43), 19.0, "fleur_n"], [SOUCHE, 14.0, "fleur_s"], [Vector2(58, 8), 13.0, "fleur_e"]],
	"buts": [["fleur_n", "fleur", "#ffd23f"], ["fleur_s", "fleur", "#ff6f9f"], ["fleur_e", "fleur", "#6fb8ff"]], "buts_finis": "Leur sève rejoint l'Arbre-Mère. La porte à ses pieds s'ouvre !",
	"carte": {"mots": [[V.call(-14, 13), "Perchebourg"], [V.call(-66, 14), "Vallée"], [V.call(34, -46), "Arbre-Mère"], [V.call(-27, -30), "Jardins"], [V.call(30, 28), "Totems"], [V.call(-12, 37), "Course"], [V.call(38, 50), "Grignotes"], [V.call(-54, 30), "Plage"]],
		"buts": [["fleur_n", V.call(-28, -51), "#ffd23f"], ["fleur_s", SOUCHE, "#ff6f9f"], ["fleur_e", V.call(61, 8), "#6fb8ff"]]},
	"formes": [
		# les massifs : l'entree a l'ouest, le creux de la fleur a l'est, la niche aux ronces au nord-est
		["boite", V.call(-77, 14), V.call(6.5, 9), 6.5], ["couloir", V.call(-62, 14), V.call(-69.4, 14), 2.6, 0.0],
		["boite", V.call(63, 8), V.call(12, 11.5), 13.0], ["couloir", V.call(47, 8), V.call(56, 8), 1.9, 0.0], ["fosse", V.call(60.5, 8), 5.8, 0.0],
		["boite", V.call(65, -54), V.call(11, 13), 6.5], ["couloir", V.call(50, -54), V.call(58, -54), 1.8, 0.0], ["fosse", V.call(62, -54), 5.0, 0.0],
		["boite", V.call(-55, -52), V.call(7.5, 7.5), 6.5],   # la falaise qui cache la crique
		# les deux ravins, la plage et la crique
		["ravin", [V.call(-50, -80), V.call(-46, -50), V.call(-47, -20), V.call(-44, 14), V.call(-48, 45), V.call(-44, 80)], 3.1, -5.2], ["ravin", [V.call(-46, -12), V.call(-20, -10), V.call(10, -12), V.call(44, -8), V.call(80, -12)], 3.0, -5.2],
		["rampe", V.call(-57, 30), 0.0, V.call(-50, 30), -2.85, 1.7], ["couloir", V.call(-50, 30), V.call(-48.2, 30), 1.7, -2.85], ["fosse", V.call(-51.6, -52), 3.0, -2.85], ["rampe", V.call(-50.6, -52), -2.85, V.call(-48.0, -51.2), -3.55, 2.5],   # la rive descend en pente douce dans l'eau
		# le nord : deux jardins, l'aiguille de la fleur, l'aiguille du nid
		["fosse", V.call(-26, -34), 7.0, 8.0], ["fosse", V.call(-28, -50.5), 4.6, 16.6], ["fosse", V.call(14, -60), 3.4, 10.0],
		# le sud : la souche geante et son fosse
		["fosse", SOUCHE, 12.8, -5.2], ["fosse", SOUCHE, 6.0, 9.0],
		["chemin", [V.call(-71, 14), V.call(-52, 14), V.call(-38, 14), V.call(-24, 13), V.call(-12, 13)], 1.5], ["place", V.call(-12, 12.5), 5.5], ["place", V.call(-60, 14), 4.0], ["chemin", [V.call(-58, 16), V.call(-57, 30), V.call(-50, 30)], 1.1],
		["chemin", [V.call(-12, 13), V.call(0, 13), V.call(5, 2), V.call(4, -2), V.call(4, -20), V.call(-8, -23), V.call(-26, -24)], 1.3], ["place", V.call(0, -21), 3.0], ["chemin", [V.call(4, -20), V.call(18, -26), V.call(34, -31), V.call(34, -37)], 1.4], ["place", V.call(34, -33), 5.0],
		["chemin", [V.call(0, 13), V.call(12, 18), V.call(30, 10), V.call(47, 8), V.call(56, 8)], 1.3], ["chemin", [V.call(12, 18), V.call(8, 32), V.call(6, 45)], 1.3], ["chemin", [V.call(12, 18), V.call(24, 25), V.call(30, 28)], 1.1], ["place", V.call(30, 28), 5.0], ["chemin", [V.call(30, 33), V.call(38, 50)], 1.1], ["place", V.call(38, 50), 5.5],
		["chemin", [V.call(-12, 13), V.call(-6, 28), V.call(-10, 38)], 1.1], ["chemin", [V.call(34, -31), V.call(44, -34), V.call(50, -54), V.call(60, -54)], 1.1],
	],
	"decor": {"arbre_fougere": 58, "arbre_dragon": 26, "crosse": 120, "clochette": 150, "fougere": 330, "champignon": 70, "souche": 14, "rocher": 22, "fleur": 320, "herbe": 8200, "menhir": 4},
	"libre": [[V.call(-64, 14), 5.0], [V.call(-51, 14), 5.0], [V.call(-37, 14), 4.0], [V.call(-50, 30), 5.0], [A, 6.5], [B, 6.5], [C, 6.5], [V.call(-12, 13), 6.5], [V.call(4, -11), 9.5], [V.call(0, -21), 4.0], [V.call(-26, -23), 5.0], [V.call(-26, -34), 7.0], [V.call(-28, -50.5), 5.0], [V.call(14, -60), 4.0], [MERE, 17.0], [V.call(42, 8), 7.0], [V.call(48, 8), 5.0], [V.call(60, 8), 5.0],
		[SOUCHE, 13.0], [V.call(6, 43), 4.5], [V.call(30, 28), 6.0], [V.call(38, 50), 7.0], [V.call(-10, 39), 4.0], [V.call(-18, 43), 2.5], [V.call(-30, 46), 2.5], [V.call(-35, 56), 2.5], [V.call(-27, 66), 2.5], [V.call(-15, 63), 2.5], [V.call(-13, 51), 2.5], [V.call(50, -54), 4.0], [V.call(62, -54), 4.0], [V.call(26, -33), 4.0], [V.call(-51.6, -52), 3.0]],
	"objets": [
		# l'entree : la liane-pont
		{"g": "passage", "id": "retour_vallee_f", "p": V.call(-71, 14), "a": PI / 2, "vers": "vallee", "mains": 0, "entrer": "Retourner dans la Vallée des Fougères", "arrive": Vector3(66.5, 0, -24), "cap": -PI / 2},
		{"g": "source", "id": "lianepont", "p": V.call(-52.6, 11.4), "a": 0.5}, {"g": "panneau", "p": V.call(-55.6, 17.4), "a": 1.0, "txt": ["Le ravin coupe la forêt en deux. Tout au fond, l'eau est froide.", "La liane-pont s'accroche devant toi, au bord du vide. Elle peut aussi s'accrocher à un mur."]}, {"g": "ambre", "p": V.call(-60, 8)},
		# Perchebourg : trois geants, trois terrasses
		{"g": "geant", "p": A, "a": 0.35, "droit": true}, {"g": "terrasse", "p": A, "h": 7.5, "a": 1.2}, {"g": "escalier", "p": A, "de": -6.15, "tour": 5.6, "haut": 7.5},
		{"g": "geant", "p": B, "a": 1.4}, {"g": "terrasse", "p": B, "h": 7.5, "a": -0.9}, {"g": "geant", "p": C, "a": 2.5}, {"g": "terrasse", "p": C, "h": 7.5, "a": PI},
		{"g": "pont", "de": Vector3(-16.68, 7.5, 7.41), "vers": Vector3(-9.32, 7.5, 6.59)},
		{"g": "decor", "m": "cabane", "p": V.call(-1.9, 9.2), "h": 7.5, "a": -2.4, "r": 1.35, "lum": "#ffd08a"}, {"g": "decor", "m": "cabane", "p": V.call(-10.2, 23.6), "h": 7.5, "a": -1.9, "r": 1.35, "lum": "#ffd08a"}, {"g": "decor", "m": "cabane", "p": V.call(-17.2, 13.2), "a": 1.6, "r": 1.4, "lum": "#ffd08a"}, {"g": "decor", "m": "cabane", "p": V.call(-3.6, 17.6), "a": -2.3, "r": 1.4, "lum": "#ffd08a"},
		{"g": "source", "id": "feu", "p": V.call(-13.8, 9.6)}, {"g": "pnj", "m": "pepin", "nom": "Pépin", "p": V.call(-9.6, 10.6), "a": -0.6, "id": "pepin", "s": 0.82}, {"g": "pnj", "m": "seve", "nom": "Nonna Sève", "p": V.call(-5.6, 10.2), "h": 7.5, "a": -0.9, "id": "seve"}, {"g": "pnj", "m": "bourdon", "nom": "Bourdon", "p": V.call(-17.6, 20.4), "h": 7.5, "a": -2.6, "id": "bourdon"},
		{"g": "source", "id": "scarabee", "p": V.call(-12.6, 18.7), "h": 7.5, "a": 2.4}, {"g": "voyage", "id": "foret_village", "p": V.call(-8.4, 15.8), "a": 0.7}, {"g": "ambre", "p": V.call(-19.5, 5.0), "h": 7.5}, {"g": "ambre", "p": V.call(-14, 27)},
		{"g": "panneau", "p": V.call(-24.8, 13.6), "a": 0.4, "txt": ["Perchebourg est là-haut, dans les branches. Suis l'escalier de champignons.", "Nonna Sève t'attend au bout du pont."]},
		# le tronc couche, puis la graine
		{"g": "tronccouche", "p": V.call(4, -11), "h": 0.12}, {"g": "source", "id": "graine", "p": V.call(-1.6, -21.4)}, {"g": "panneau", "p": V.call(1.6, -23.6), "a": 0.4, "txt": ["Peins la graine, puis monte dessus : elle grandit d'un coup et te soulève.", "Sur la terre noire, elle devient aussi haute qu'une falaise. Elle porte aussi les choses."]}, {"g": "ambre", "p": V.call(4, -11), "h": 0.2},
		# les jardins du nord
		{"g": "terreau", "id": "t_nord", "p": V.call(-26, -25.0)}, {"g": "terreau", "id": "t_haut", "p": V.call(-27, -37.6)}, {"g": "fleur", "id": "fleur_n", "p": V.call(-28, -51.6), "c": "#ffd23f", "veine": [V.call(-28, -46), V.call(-19, -41), V.call(-8, -39), V.call(6, -36), V.call(20, -33), V.call(33, -37)]},
		{"g": "panneau", "p": V.call(-20.6, -24.6), "a": -0.4, "txt": ["Terre noire, terre qui pousse. Deux jardins, l'un au-dessus de l'autre.", "Du plus haut, l'aiguille de la fleur n'est plus qu'à une liane."]}, {"g": "ambre", "p": V.call(-23, -31)},
		{"g": "nid", "p": V.call(14, -60)}, {"g": "oeuf", "id": "oeuf_nid", "don": "vie", "p": V.call(14, -60), "a": -1.2}, {"g": "ambre", "p": V.call(-31.4, -50.5)},
		# la souche geante, au sud
		{"g": "ecorce", "p": V.call(6, 51.5), "h": 0.0, "a": PI, "haut": 9.0}, {"g": "fleur", "id": "fleur_s", "p": V.call(6, 59.6), "c": "#ff6f9f", "veine": [V.call(6, 44), V.call(8, 32), V.call(12, 19), V.call(6, 2), V.call(4, -20), V.call(18, -27), V.call(35, -37)]},
		{"g": "panneau", "p": V.call(10, 41.6), "a": 0.5, "txt": ["Le scarabée porteur ne sait faire que deux choses : marcher tout droit et grimper aux écorces. Même sur une liane !", "Bourdon en élève un à Perchebourg, sur la troisième terrasse."]}, {"g": "ambre", "p": V.call(8.4, 61)},
		# le creux de l'est : un oeil tout la-haut, et une dalle
		{"g": "geant", "p": V.call(42, 3), "a": 0.39}, {"g": "decor", "m": "polypore", "p": V.call(42, 5.7), "h": 7.55, "r": 0.0}, {"g": "oeil", "id": "of", "fait": "porte_f", "p": V.call(42, 5.9), "h": 7.58, "a": 0.0, "lum": 4.4}, {"g": "terreau", "id": "t_est", "p": V.call(42, 9.0)}, {"g": "dalle", "id": "df", "p": V.call(47.6, 5.0)}, {"g": "porte", "id": "porte_f", "cond": ["of", "df"], "libre": "fleur_e", "p": V.call(52.6, 8), "a": PI / 2},
		{"g": "fleur", "id": "fleur_e", "p": V.call(62, 8), "a": -PI / 2, "c": "#6fb8ff", "veine": [V.call(56, 8), V.call(47, 8), V.call(37, 9), V.call(32, 0), V.call(32, -20), V.call(36, -37)]}, {"g": "panneau", "p": V.call(37.6, 12.4), "a": 0.5, "txt": ["Un œil de cristal dort contre le tronc, tout là-haut. Il n'attend qu'une lumière.", "Et si la lumière prenait la graine pour monter ?"]}, {"g": "ambre", "p": V.call(63, 12)},
		# totems, course, camp
		{"g": "totems", "id": "totems_f", "p": V.call(30, 28)}, {"g": "oeuf", "id": "oeuf_totems", "don": "ocre", "p": V.call(30, 28), "cond": ["totems_f"]}, {"g": "panneau", "p": V.call(24.4, 30.8), "a": 0.8, "txt": ["Quatre becs, un seul cœur. Que tous regardent le milieu.", "Mais quand un totem tourne, son voisin de droite tourne aussi."]},
		{"g": "course", "id": "course_f", "p": V.call(-10, 38), "a": -0.8, "temps": 21.0, "pts": [Vector3(-18, 0, 43), Vector3(-30, 0, 46), Vector3(-35, 0, 56), Vector3(-27, 0, 66), Vector3(-15, 0, 63), Vector3(-13, 0, 51), Vector3(-11, 0, 41)]}, {"g": "oeuf", "id": "oeuf_course", "don": "ambres", "p": V.call(-7.4, 40.4), "a": -0.6, "cond": ["course_f"]},
		{"g": "camp", "id": "camp_f", "m": "grignote", "p": V.call(38, 50), "n": 3, "r": 11.0}, {"g": "oeuf", "id": "oeuf_grignotes", "don": "ambres", "p": V.call(38, 50), "cond": ["camp_f"]}, {"g": "panneau", "p": V.call(31.4, 40.6), "a": 0.5, "txt": ["Attention, Grignotes ! Elles adorent l'ocre : tout ce que tu peins, elles le croquent.", "Un Raptounet leur fait passer l'appétit."]},
		# la niche aux ronces, la crique
		{"g": "ronces", "id": "r_f", "p": V.call(54.6, -54), "a": PI / 2}, {"g": "oeuf", "id": "oeuf_ronces_f", "don": "ocre", "p": V.call(63, -54), "a": -PI / 2}, {"g": "oeuf", "id": "oeuf_crique", "don": "vie", "p": V.call(-52.4, -52), "a": PI / 2}, {"g": "panneau", "p": V.call(-58.6, 26.6), "a": 0.6, "txt": ["Une petite plage, au fond du ravin. L'eau y coule vers le nord.", "Au bout du voyage, une crique que personne n'a vue."]},
		# Pepin joue a cache-cache
		{"g": "moussu", "id": "moussu_1", "p": V.call(-65, 24.6)}, {"g": "moussu", "id": "moussu_2", "p": V.call(-37, -3.4)}, {"g": "moussu", "id": "moussu_3", "p": V.call(-30.6, -36.4)}, {"g": "moussu", "id": "moussu_4", "p": V.call(66, -32)}, {"g": "moussu", "id": "moussu_5", "p": V.call(49, 66)},
		# l'Arbre-Mere
		{"g": "mere", "id": "mere", "p": MERE}, {"g": "decor", "m": "polypore", "p": V.call(34.7, -36.8), "h": 2.6, "b": Vector3(2.9, 2.8, 2.8), "r": 0.0},   # il bouche le creux entre la porte et les racines
		 {"g": "passage", "id": "porte_mere", "p": MERE + Vector2(0, 9.0), "a": 0.0, "s": 1.0, "vers": "arbre", "mains": 0, "cond": ["fleur_n", "fleur_s", "fleur_e"], "entrer": "Entrer dans l'Arbre-Mère", "sans": ["Elle dort, toute blanche. Sa porte est fermée.", "Des perles de sève éteintes partent de ses racines. Suis-les : au bout de chaque chemin dort une Grande Fleur."]},
		{"g": "voyage", "id": "foret_mere", "p": V.call(25.4, -34.4), "a": 0.6},
		{"g": "ambre", "p": V.call(20, -8 - 14)}, {"g": "ambre", "p": V.call(56, 34)}, {"g": "ambre", "p": V.call(-62, -20)}, {"g": "ambre", "p": V.call(24, 60)}, {"g": "ambre", "p": V.call(-30, 58)}, {"g": "ambre", "p": V.call(60, -24)}, {"g": "ambre", "p": V.call(-6, -46)}, {"g": "ambre", "p": V.call(18, 2)},
		{"g": "decor", "m": "arche", "p": V.call(-38.6, 14), "a": PI / 2, "r": 0.0}, {"g": "decor", "m": "arche", "p": V.call(12, -24.2), "a": 1.95, "r": 0.0},
	]}
	for g in [[-61, -6], [-62, 42], [-34, 30], [16, 10], [20, 41], [51, 34], [62, 58], [28, 67], [-64, -40], [-60, -64], [-8, -33], [-2, -66], [51, -24], [67, -30], [-38, -26]]: r.objets.append({"g": "geant", "p": Vector2(g[0], g[1]), "a": fmod(absf(g[0] * 1.7 + g[1]), 6.28)})
	return r

static func fleurs() -> int: return int(Etat.fait("fleur_n")) + int(Etat.fait("fleur_s")) + int(Etat.fait("fleur_e"))
static func objectif(m: Monde) -> String:
	if Etat.fait("cerf"): return "L'Arbre-Mère est réveillée. Il reste des trésors à trouver !" if Etat.fait("mammouth") else ("L'Arbre-Mère est réveillée ! La toundra t'attend, au nord-ouest de la Vallée" if Etat.fait("vu_toundra") else "L'Arbre-Mère est réveillée ! Une porte s'est ouverte au nord-ouest de la Vallée")
	if not Etat.connus.has("lianepont") and m.heros.global_position.x < -44: return "Touche le petit pont de lianes, près du ravin"
	if not Etat.fait("vu_seve") and fleurs() < 3: return "Monte à Perchebourg et parle à Nonna Sève"
	return "Réveille les trois Grandes Fleurs (%d sur 3)" % fleurs() if fleurs() < 3 else "Entre dans l'Arbre-Mère, au nord-est"

static func parler(_m: Monde, x: Mecanisme) -> Array:
	var l: Array = []
	match x.id:
		"seve":
			if Etat.fait("cerf"): l = ["L'Arbre-Mère a ouvert les yeux ! J'en ai la sève toute retournée.", "Reviens grimper quand tu veux, Ougo. Ici, tu as ta branche."]
			elif not Etat.fait("vu_seve") and fleurs() < 3: Etat.faire("vu_seve"); l = ["Tiens donc, un petit poilu qui grimpe ! Je suis Nonna Sève, la doyenne de Perchebourg.", "L'Arbre-Mère s'est endormie, toute blanche. Et quand elle dort, la forêt oublie de pousser.", "Trois Grandes Fleurs la nourrissent : au nord, au sud et à l'est. Réveille-les, et leur sève coulera jusqu'à elle.", "Mais prends garde. Dans son ventre galope le Cerf aux Mille Bois, et il ne reconnaît plus personne."]
			elif fleurs() < 3:
				l = ["Plus qu'une Grande Fleur à réveiller !" if fleurs() == 2 else "Il reste %d Grandes Fleurs à réveiller." % (3 - fleurs())]
				if not Etat.connus.has("graine"): l.append("Passe le ravin par le tronc couché, au nord. Il y pousse une graine qui grandit d'un coup.")
				elif not Etat.fait("fleur_n"): l.append("Au nord, cherche la terre noire. Une graine posée dessus monte aussi haut qu'une falaise.")
				elif not Etat.connus.has("scarabee"): l.append("Va voir Bourdon, sur la troisième terrasse. Il n'y a plus de pont ? Fais-en un !")
				elif not Etat.fait("fleur_s"): l.append("Au sud, la souche géante est couverte d'écorce. Les scarabées adorent l'écorce.")
				else: l.append("À l'est, un œil de cristal dort en haut d'un géant. Il lui faut de la lumière, là-haut, et du poids sur la dalle.")
			else: l = ["Les trois sont ouvertes ! Tu as vu les perles de sève briller par terre ?", "Suis-les jusqu'à l'Arbre-Mère. Sa porte est à ses pieds."]
		"bourdon":
			if Etat.ambres >= 10 and not Etat.fait("troc_f"): Etat.ambres -= 10; Etat.ocre_max += 1; Etat.faire("troc_f"); Sons.jouer("gagne", x.global_position); l = ["Dix perles d'ambre ! Mes scarabées vont briller comme des étoiles.", "Prends ce pot d'ocre. Je m'en servais pour peindre leurs carapaces."]
			else: l = ["Bzz… pardon. Bourdon, éleveur de scarabées. Pose la main sur celui-là, il est très poli.", "Il marche tout droit, là où tu regardais en le peignant. Devant une écorce, il grimpe. Tiens-toi bien à sa corne !"]; if not Etat.fait("troc_f"): l.append("Si tu as dix perles d'ambre, j'ai un pot d'ocre à échanger.")
		"pepin":
			var n := 0; for f in Etat.faits: n += int(str(f).begins_with("moussu_"))
			if n >= 5 and not Etat.fait("merci_pepin"): Etat.faire("merci_pepin"); Etat.vie_max += 1; Etat.vie = Etat.vie_max; Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["Tous les cinq ! Tu es trop fort à cache-cache !", "Tiens, c'est une braise de foudre. Elle ne s'éteint jamais. Moi, j'ai peur de me brûler."]
			elif Etat.fait("merci_pepin"): l = ["On refait une partie ? Cette fois, c'est moi qui me cache. Ferme les yeux !"]
			else: l = ["Chut ! On joue à cache-cache, mes cinq Moussus et moi.", "Mais je ne les trouve plus… Tends l'oreille : ils ne peuvent pas s'empêcher de rire. (%d sur 5)" % n]
	return l
