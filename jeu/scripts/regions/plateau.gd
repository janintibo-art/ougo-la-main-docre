extends RefCounted
# Region 9 : le Plateau des Geants. « L'eclair va droit. Le miroir le tourne. La pierre d'orage le garde. Et a chaque coup de tonnerre, les menhirs font un pas. »
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Plateau des Géants", "taille": 160.0, "pas": 0.5, "base": 0.0, "houle": 0.5, "eau": -3.0, "depart": Vector3(0, 0, 64), "musique": "toundra", "bord": 73.0, "palette": "plateau",
	"carte": {"mots": [[V.call(6, 34), "Grondeville"], [V.call(0, 69), "Vallée"], [V.call(-46, 20), "Champ des Marcheurs"], [V.call(46, 14), "Cour des Miroirs"], [V.call(-34, -40), "Marmite d'Orage"], [V.call(44, -44), "Rang d'Oignons"]], "buts": []},
	"formes": [
		["boite", V.call(0, 77), V.call(9, 6.5), 6.5], ["couloir", V.call(0, 62), V.call(0, 69.4), 2.6, 0.0],
		# les hautes tables de roche, et les allees entre elles
		["boite", V.call(-24, 44), V.call(9, 7), 5.0], ["boite", V.call(30, 48), V.call(10, 6), 5.5], ["boite", V.call(-66, 2), V.call(8, 30), 6.5], ["boite", V.call(68, 0), V.call(7, 32), 6.0], ["boite", V.call(-14, -46), V.call(6, 14), 6.0], ["boite", V.call(18, -48), V.call(6, 12), 6.0], ["boite", V.call(0, -76), V.call(80, 6), 8.0],
		["plateau", V.call(0, -14), 13.0, 1.2], ["fosse", V.call(-36, -42), 13.0, -1.6], ["rampe", V.call(-24, -30), 0.0, V.call(-31, -37), -1.6, 3.0],
		["fosse", V.call(-44, 14), 14.0, 0.0], ["fosse", V.call(46, 14), 14.0, 0.0], ["place", V.call(6, 34), 8.0], ["chemin", [V.call(0, 70), V.call(2, 48), V.call(6, 34)], 1.5], ["chemin", [V.call(6, 34), V.call(-20, 26), V.call(-46, 20)], 1.3], ["chemin", [V.call(6, 34), V.call(28, 24), V.call(46, 14)], 1.3], ["chemin", [V.call(6, 34), V.call(2, 14), V.call(0, 0)], 1.3], ["chemin", [V.call(-14, -16), V.call(-24, -30)], 1.3],
	],
	"decor": {"herbe": 1600, "fleur": 120},
	"libre": [[V.call(0, 60), 8.0], [V.call(6, 34), 10.0], [V.call(-40, 14), 16.0], [V.call(46, 14), 16.0]],
	"objets": [
		{"g": "source", "id": "marcheur", "p": V.call(-40, 26), "a": 1.2}, {"g": "source", "id": "miroir", "p": V.call(40, 24), "a": 0.0}, {"g": "source", "id": "orage", "p": V.call(-30, -26), "a": 0.4},
		{"g": "totemorage", "id": "pg_t1", "p": V.call(38, 6), "a": PI / 2}, {"g": "oeilorage", "id": "pg_o1", "p": V.call(48, 18), "a": PI},
		{"g": "dalle", "id": "pg_d1", "p": V.call(-46, 14), "poids": 3},
	]}
static func objectif(_m: Monde) -> String: return "Écoute le tonnerre"
static func gardien_soigne(_m: Monde) -> void: pass
static func parler(_m: Monde, _x: Mecanisme) -> Array: return []
