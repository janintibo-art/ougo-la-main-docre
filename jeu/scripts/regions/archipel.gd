extends RefCounted
# Region 8 : l'Archipel des Coquilles. Un lagon que l'on parcourt deux fois : dessus, et a pied sur le fond, dans une bulle. « L'air remonte. Le lourd descend. Le courant emporte ce qui flotte. »
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Archipel des Coquilles", "taille": 160.0, "pas": 0.5, "base": -4.6, "houle": 1.1, "eau": -0.45, "lagon": true, "depart": Vector3(0, 0, -62), "musique": "marais", "bord": 73.0, "palette": "archipel",
	"blancs": [], "buts": [], "buts_finis": "",
	"carte": {"mots": [[V.call(0, -66), "Le Premier Bain"], [V.call(-6, -34), "Port-Coquille"], [V.call(-46, -18), "Jardin de Corail"], [V.call(48, -14), "Pinces-Plates"], [V.call(0, 58), "L'Anneau"], [V.call(0, 12), "Île Blanche"], [V.call(-50, 44), "L'Épave"], [V.call(54, 46), "Le Phare"]], "buts": []},
	"formes": [
		# la Plage du Premier Bain : une anse fermee par deux bras de roche
		["boite", V.call(0, -78), V.call(30, 5), 7.0], ["plateau", V.call(0, -65), 11.0, 0.5], ["boite", V.call(-17, -62), V.call(5, 11), 6.0], ["boite", V.call(17, -62), V.call(5, 11), 6.0], ["rampe", V.call(0, -57), 0.5, V.call(0, -44), -4.6, 4.5],
		# Port-Coquille
		["plateau", V.call(-8, -30), 9.0, 0.7], ["rampe", V.call(-3, -33), 0.7, V.call(6, -40), -4.6, 3.0],
		# le Jardin de Corail, Pinces-Plates
		["plateau", V.call(-52, -18), 9.0, 0.8], ["rampe", V.call(-46, -18), 0.8, V.call(-32, -20), -4.6, 3.0], ["plateau", V.call(52, -14), 10.0, 1.2], ["rampe", V.call(45, -14), 1.2, V.call(32, -16), -4.6, 3.0],
		# l'atoll du sud, l'epave, le phare
		["plateau", V.call(0, 62), 7.0, 0.7], ["rampe", V.call(0, 57), 0.7, V.call(0, 46), -4.6, 3.0], ["fosse", V.call(-50, 44), 13.0, -5.6], ["plateau", V.call(56, 46), 8.0, 1.0], ["rampe", V.call(50, 45), 1.0, V.call(38, 42), -4.6, 3.0],
		["chemin", [V.call(0, -68), V.call(0, -45), V.call(6, -38), V.call(0, -8)], 1.6],
	],
	"decor": {}, "libre": [],
	"objets": [{"g": "ambre", "p": V.call(3, -47)}, {"g": "ambre", "p": V.call(0, -20)},
		{"g": "flot", "pts": [V.call(-22, -14), V.call(22, -14)], "l": 3.0, "v": 5.6, "bas": true},
		{"g": "flot", "pts": [V.call(20, -52), V.call(26, -34), V.call(22, -8), V.call(26, 20)], "l": 3.5, "v": 4.5}],
	}
static func objectif(_m: Monde) -> String: return "Essai : entre dans l'eau avec une bulle"
static func gardien_soigne(_m: Monde) -> void: pass
static func parler(_m: Monde, _x: Mecanisme) -> Array: return []
