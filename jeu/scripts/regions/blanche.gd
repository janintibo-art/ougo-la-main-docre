extends RefCounted
# La Page Blanche : trois pages encore, puis le Blanc lui-meme. Il n'a jamais mange le monde. Il l'efface avant qu'on ne le quitte.
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "La Page Blanche", "taille": 120.0, "pas": 0.5, "base": -11.0, "houle": 0.2, "eau": -8.0, "nues": true, "depart": Vector3(0, 0.2, 48), "musique": "page", "musique_fin": "coeur_fin", "bord": 999.0, "palette": "coeur",
	"sans_pont": "La liane glisse sur le papier. Ici, il faut trouver le bon pli.", "poils_dit": "C'est du papier glacé : la peinture glisse. Seuls les pointillés la retiennent.", "sans_pose": [[V.call(0, 4), 11.5, -50.0]],
	"blancs": [[V.call(0, 0), 84.0, "blanc"]], "reprises": [["bl_pli_1", Vector3(0, 0.2, 11)], ["bl_pli_2", Vector3(0, 0.2, -16)]], "buts": [["bl_pli_1", "tache", "#ff6f61"], ["bl_pli_2", "tache", "#35b8e0"], ["blanc", "tache", "#ffd34f"]],
	"formes": [
		["aire", V.call(0, 46), V.call(6, 6), 0.0], ["couloir", V.call(0, 46), V.call(0, 34), 2.0, 0.0], ["aire", V.call(0, 31), V.call(11, 8), 0.0], ["aire", V.call(0, 5), V.call(9, 11), 0.0], ["fosse", V.call(0, -31), 17.0, 0.0], ["aire", V.call(0, -17), V.call(4, 4), 0.0],
		["aire", V.call(-9, -27), V.call(1.2, 1.2), 2.8], ["aire", V.call(9, -27), V.call(1.2, 1.2), 2.8], ["place", V.call(0, -31), 7.0], ["chemin", [V.call(0, 50), V.call(0, 26)], 1.2],
	],
	"decor": {"herbe": 700, "fleur": 70}, "libre": [],
	"objets": [
		{"g": "passage", "id": "bl_sortie", "p": V.call(0, 51.0), "a": PI, "vers": "coeur", "mains": 0, "entrer": "Ressortir dans la Marge", "arrive": Vector3(-9, 0.2, -1.5), "cap": 0.0}, {"g": "panneau", "p": V.call(3.4, 46), "a": -0.5, "txt": ["Page zéro.", "Avant toutes les autres, il y avait celle-ci. On l'a tournée trop vite."]},
		# 1. la page legere et la gomme gourmande
		{"g": "pli", "id": "bl_pli_1", "p": V.call(0, 15.4), "h": 0.02, "n": 8.4, "retombe": true, "t": 2.2, "tient": 3.0}, {"g": "gomme", "id": "bl_g_1", "p": V.call(4, 30), "pts": [V.call(4, 30), V.call(-4, 30)], "v": 3.4, "gourmande": true, "flair": 16.0}, {"g": "panneau", "p": V.call(-4.0, 36.4), "a": 0.4, "txt": ["Il faut trois secondes à cette page pour s'endormir sous un poids.", "Il faut deux secondes à la gomme pour le manger. Sauf si elle mange ailleurs."]}, {"g": "ambre", "p": V.call(9, 36)},
		# 2. le courant d'air dessine
		{"g": "panneau", "p": V.call(-4.6, 9.4), "a": 0.5, "txt": ["Cette page attend un courant d'air. Et la peinture glisse.", "La légende dit : « Je souffle, je salue, et j'ai des plumes de fête. »"]}, {"g": "pli", "id": "bl_pli_2", "p": V.call(0, -5.0), "h": 0.02, "a": PI, "n": 9.6, "vent": true}, {"g": "pointille", "id": "bl_pt_1", "e": "eventail", "flou": true, "p": V.call(0, -1.4), "a": PI, "r": 1.6, "txt": ["Une forme toute floue. La légende est sur la pierre, à côté."]}, {"g": "ambre", "p": V.call(-7, -3)},
		# 3. le Blanc
		{"g": "boss", "id": "blanc", "p": V.call(0, -31)},
	]}
static func objectif(m: Monde) -> String:
	if Etat.fait("blanc"): return "Le monde a retrouvé ses couleurs. Toutes."
	if not Etat.fait("bl_pli_1"): return "Endors la page sous un poids, loin de la gomme"
	if not Etat.fait("bl_pli_2"): return "Trouve de quoi coucher la page sans languette"
	return m.boss.conseil()
static func gardien_soigne(m: Monde) -> void:
	m.plus_tard(2.4, func() -> void: m.hud.parler("Le Blanc", ["C'est… une main. C'est la mienne ?", "Je croyais que j'étais vide. J'étais juste au début.", "Tous ces dessins, je les effaçais avant qu'ils partent. Comme ça, c'était moi qui décidais.", "Mais eux, là, ils sont restés. Alors je veux bien qu'on dessine sur moi. Partout. Même de travers.", "Reviens me montrer, petit poilu."], func() -> void: m.hud.ouvrir_fin()))
static func parler(_m: Monde, _x: Mecanisme) -> Array: return []
