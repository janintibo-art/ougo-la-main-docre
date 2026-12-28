extends RefCounted
# Dans la tete de Grand-Pere : la nageuse des sables, un pont pour le chant, le sablier du berceau, puis la Reine Scorpion.
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Dans la tête de Grand-Père", "taille": 120.0, "pas": 0.5, "base": 19.0, "houle": 1.5, "eau": -8.0, "voiles": true, "sel": true, "depart": Vector3(0, 0, 48), "musique": "crane", "musique_fin": "desert", "bord": 999.0, "sombre": true, "plafond": 18.0, "palette": "crane",
	"refus": [{"p": V.call(-36, -12), "r": 10.4, "txt": "Du sel ! La peinture s'effrite.", "sauf": [{"p": V.call(-33.5, -17.2), "r": 1.5, "id": "os"}, {"p": V.call(-33.6, -20.3), "r": 0.62}, {"p": V.call(-36, -20.3), "r": 1.6}]}, {"p": V.call(-25.5, -12), "r": 2.4, "txt": "Du sel ! La peinture s'effrite."}],
	"abri": ["reine", V.call(8, -40), 17.0, "desert", Vector3(59, 0, 0)], "reprises": [["grille_1", Vector3(0, 0, 5)], ["cotes_c", Vector3(-20, 0, -12)], ["volet_b", Vector3(-34, 8, -30)]],
	"buts": [["voix_o", "voix", "#4aa8ff"], ["voix_n", "voix", "#ff7ab8"], ["voix_s", "voix", "#ffd166"]],
	"formes": [
		["fosse", V.call(0, 46), 6.5, 0.0], ["couloir", V.call(0, 46), V.call(0, 33), 1.9, 0.0],
		["couloir", V.call(0, 28), V.call(0, 16), 6.0, 0.0], ["couloir", V.call(0, 10), V.call(0, -4), 1.9, 0.0],
		["fosse", V.call(0, -12), 8.5, 0.0], ["couloir", V.call(-7, -12), V.call(-27, -12), 1.6, 0.0], ["couloir", V.call(-12, -14.2), V.call(-12, -9.8), 1.6, -2.4],
		["fosse", V.call(-36, -12), 10.0, 0.0], ["couloir", V.call(-36, -23.1), V.call(-36, -33.4), 2.0, 8.0], ["rampe", V.call(-36, -32), 8.0, V.call(-12, -40), 0.0, 2.0], ["couloir", V.call(-12, -40), V.call(-6, -40), 2.0, 0.0],
		["fosse", V.call(8, -40), 15.5, 0.0],
		["aire", V.call(0, 20), V.call(5.6, 6.6), 0.0], ["aire", V.call(8, -40), V.call(5, 5), 0.0], ["aire", V.call(17.5, -40), V.call(4, 4), 0.0], ["aire", V.call(3.3, -48.2), V.call(4, 4), 0.0], ["aire", V.call(3.3, -31.8), V.call(4, 4), 0.0], ["aire", V.call(-12, -12), V.call(1.4, 2.6), -2.4],
		["chemin", [V.call(0, 50), V.call(0, 30)], 1.4], ["chemin", [V.call(0, 11), V.call(0, -8)], 1.1], ["place", V.call(0, -12), 4.0], ["chemin", [V.call(-36, -26), V.call(-36, -32), V.call(-12, -40), V.call(-6, -40)], 1.2],
	],
	"decor": {"cristalorange": 18, "rocsable": 16, "osselet": 50, "rosesable": 14, "fleursable": 40, "lueurs": 60},
	"libre": [[V.call(0, 51.2), 3.0], [V.call(0, 47), 4.0], [V.call(0, 36), 4.0], [V.call(0, 29), 6.0], [V.call(0, 20), 8.0], [V.call(0, 12), 6.0], [V.call(0, 3), 4.0], [V.call(0, -12), 7.0], [V.call(-12, -12), 6.0], [V.call(-21, -12), 6.0], [V.call(-36, -12), 11.0], [V.call(-36, -28), 6.0], [V.call(-24, -36), 9.0], [V.call(-9, -40), 6.0], [V.call(8, -40), 14.6]],
	"objets": [
		{"g": "passage", "id": "sortie_c", "p": V.call(0, 51.5), "a": PI, "vers": "desert", "mains": 0, "entrer": "Ressortir de la tête", "arrive": Vector3(59, 0, 0), "cap": -PI / 2}, {"g": "panneau", "p": V.call(3.4, 44.2), "a": -0.5, "txt": ["Ici, Grand-Père range ses rêves. Ça résonne un peu.", "« Tout au fond, quelqu'un cherche quelque chose. Quelqu'un avec beaucoup de pieds. »"]},
		# 1. la nageuse des sables
		{"g": "mare", "p": V.call(0, 20), "t": V.call(11, 12)}, {"g": "cotes", "sorte": "grille", "id": "grille_1", "p": V.call(0, 20), "a": 0.0, "l": 12.0, "cond": ["ds"]}, {"g": "dalle", "id": "ds", "p": V.call(0, 12)}, {"g": "pimentier", "p": V.call(0, 12), "h": 3.2, "pendu": true}, {"g": "panneau", "p": V.call(4.6, 29.6), "a": -0.6, "txt": ["Les barreaux descendent jusqu'au sable. Mais pas plus bas.", "Il faudrait une nageuse. Une lourde, et qui sent les bonnes odeurs de loin."]},
		# 2. un pont pour le chant
		{"g": "chanteur", "m": "cigale", "p": V.call(4.4, -12), "a": -PI / 2}, {"g": "echine", "pts": [V.call(3.4, -12), V.call(-9.6, -12)]}, {"g": "mare", "p": V.call(-12, -12), "t": V.call(3.0, 7.0), "toujours": true, "nue": true}, {"g": "portecotes", "id": "cotes_c", "p": V.call(-15.2, -12), "a": PI / 2}, {"g": "panneau", "p": V.call(-3.4, -17.4), "a": 0.5, "txt": ["Le vide arrête les pieds. Il arrête aussi les chansons.", "Un pont pour toi, c'est bien. Un pont pour elles, c'est mieux."]}, {"g": "ambre", "p": V.call(5.4, -16.4)},
		# 3. le sablier du berceau
		{"g": "sel", "p": V.call(-36, -12), "r": 10.2}, {"g": "sel", "p": V.call(-25.5, -12), "r": 2.3}, {"g": "sablier", "p": V.call(-28, -8), "b": V.call(-36, -20.3), "haut": 8.0, "volet": "volet_b", "barre": Vector3(-36, 8, -22.4)}, {"g": "echine", "pts": [V.call(-29.6, -9.2), V.call(-33.5, -15)]}, {"g": "decor", "m": "trace_os", "p": V.call(-33.5, -17.2), "h": 0.07, "a": 0.0, "r": 0.0, "s": 1.5}, {"g": "decor", "m": "roche_argile", "p": V.call(-33.5, -20.3), "h": 0.08, "r": 0.0, "s": 0.8}, {"g": "panneau", "p": V.call(-28.6, -16.4), "a": -0.9, "txt": ["Deux colonnes, un seul sable. Quand l'une chante, l'autre monte.", "Le chanteur ne chante que s'il se croit seul. Alors, sois personne."]},
		{"g": "ambre", "p": V.call(-34.8, -28)}, {"g": "oeuf", "id": "oeuf_crane", "don": "ambres", "p": V.call(-36, -34.6), "a": 0.0}, {"g": "panneau", "p": V.call(-9, -38.6), "a": 1.2, "txt": ["Chut. Elle cherche. Elle ne voit pas très bien, mais elle court après chaque petite voix.", "Quelqu'un lui a mis huit chaussettes blanches. Elle ne sent plus rien sous ses pattes."]}, {"g": "ambre", "p": V.call(-24, -36)},
		{"g": "mare", "id": "", "p": V.call(8, -40), "r": 4.4}, {"g": "mare", "p": V.call(17.5, -40), "r": 3.4}, {"g": "mare", "p": V.call(3.3, -48.2), "r": 3.4}, {"g": "mare", "p": V.call(3.3, -31.8), "r": 3.4},
		{"g": "decor", "m": "cristalorange", "p": V.call(-3.8, 49), "r": 0.5, "lum": "#ffb06a"}, {"g": "decor", "m": "cristalorange", "p": V.call(-5.2, 30.2), "r": 0.5, "lum": "#ffb06a"}, {"g": "decor", "m": "cristalorange", "p": V.call(4.6, -5.4), "r": 0.5, "lum": "#ff9a6a"}, {"g": "decor", "m": "cristalorange", "p": V.call(-28.4, -20.0), "r": 0.5, "lum": "#ffb06a"}, {"g": "decor", "m": "cristalorange", "p": V.call(-44.4, -8.0), "r": 0.5, "lum": "#ff9a6a"}, {"g": "decor", "m": "cristalorange", "p": V.call(8, -26.4), "r": 0.5, "s": 1.4, "lum": "#ffb06a"}, {"g": "decor", "m": "cristalorange", "p": V.call(19.6, -48.8), "r": 0.5, "s": 1.4, "lum": "#ff9a6a"}, {"g": "decor", "m": "cristalorange", "p": V.call(-4.6, -47.6), "r": 0.5, "s": 1.4, "lum": "#ffb06a"},
		{"g": "boss", "id": "reine", "p": V.call(8, -40)},
	]}

static func objectif(m: Monde) -> String:
	var p: Vector3 = m.heros.global_position
	if Etat.fait("reine"): return "Ressors de la tête de Grand-Père"
	if Vector2(p.x - 8, p.z + 40).length() < 17.0 and m.boss: return m.boss.conseil()
	if not Etat.fait("grille_1"): return "Fais passer quelqu'un de lourd sous la grille"
	if not Etat.fait("cotes_c"): return "Fais traverser le chant de l'autre côté du vide"
	if not Etat.fait("volet_b"): return "Monte sur la colonne sans faire taire le chanteur"
	return "Descends vers la Reine Scorpion"

static func gardien_soigne(m: Monde) -> void:
	m.hud.gain("La Reine a retrouvé ses couleurs !", "Ses petits grimpent sur son dos, et Grand-Père fredonne.")
	m.plus_tard(6.0, func() -> void: m.hud.parler("Ougo", ["Elle n'était pas furieuse. Elle cherchait ses petits, sans rien sentir sous ses chaussettes.", "« Oh. C'est donc si jaune, le sable ? » Viens, allons le dire à tout le village !"], func() -> void: m.jeu.aller("desert", Vector3(59, 0, 0), -PI / 2)))
