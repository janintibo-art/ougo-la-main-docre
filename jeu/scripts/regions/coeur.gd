extends RefCounted
# Region 10 : le Coeur du Blanc. Un livre que personne n'a dessine. « Ce qui est en pointille attend sa peinture. Ce qui est plie attend qu'on le tire. Et la gomme repasse. »
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Le Cœur du Blanc", "taille": 160.0, "pas": 0.5, "base": -11.0, "houle": 0.2, "eau": -8.0, "nues": true, "depart": Vector3(0, 0, 60), "musique": "plateau", "bord": 73.0, "palette": "coeur",
	"blancs": [[V.call(-44, 8), 50.0, "co_page"], [V.call(44, 8), 50.0, "co_cahier"], [V.call(0, -46), 46.0, "co_gomme"]],
	"buts": [["co_page", "tache", "#ff6f61"], ["co_cahier", "tache", "#35b8e0"], ["co_gomme", "tache", "#ffd34f"]], "buts_finis": "Trois taches de couleur. La Page Blanche attend, au milieu.",
	"formes": [
		["aire", V.call(0, 57), V.call(12, 9), 0.0], ["aire", V.call(0, 41), V.call(5, 4), 0.0], ["aire", V.call(0, 26), V.call(9.5, 5), 0.0], ["couloir", V.call(0, 22), V.call(0, 14), 1.7, 0.0],
		["aire", V.call(0, 4), V.call(18, 11), 0.0], ["aire", V.call(-46, 4), V.call(16, 22), 0.0], ["aire", V.call(46, 4), V.call(16, 22), 0.0], ["aire", V.call(0, -44), V.call(20, 18), 0.0],
	],
	"decor": {"lueurs": 30},
	"libre": [],
	"objets": [
		{"g": "panneau", "p": V.call(3.6, 61), "a": -0.4, "txt": ["Page un.", "(Le reste de la page est vide.)"]}, {"g": "ambre", "p": V.call(-8, 62)},
		# le pointille : un rondin que personne n'a fini
		{"g": "pointille", "id": "co_pt_1", "e": "rondin", "p": V.call(0, 46.5), "h": -0.78, "r": 2.6}, {"g": "panneau", "p": V.call(3.4, 51), "a": -0.4, "txt": ["Ici, quelqu'un a commencé un pont. Il est parti goûter.", "Ce qui est en pointillé attend sa peinture. La bonne."]},
		# le pli : la page debout, de l'autre cote du vide
		{"g": "pli", "id": "co_pli_1", "p": V.call(0, 30.6), "h": 0.02, "n": 6.8, "l": 3.0}, {"g": "panneau", "p": V.call(3.4, 39.4), "a": -0.4, "txt": ["Les pages debout s'ennuient. Elles préfèrent se coucher.", "Attrape la languette avec ta liane, et recule."]},
		# la gomme : elle efface la pierre avant qu'elle ne seche
		{"g": "gomme", "id": "co_g_1", "p": V.call(-1.5, 25), "pts": [V.call(-7, 25), V.call(7.4, 25)], "v": 3.6}, {"g": "dalle", "id": "co_d_1", "p": V.call(6.4, 25)}, {"g": "pointille", "id": "co_pt_2", "e": "bloc", "p": V.call(2.4, 25), "r": 1.1}, {"g": "seche", "id": "co_sec_1", "p": V.call(6.4, 25), "dalle": "co_d_1", "t": 7.0}, {"g": "barriere", "p": V.call(0, 18.6), "l": 6.0, "cond": ["co_sec_1"]}, {"g": "panneau", "p": V.call(-4.4, 29.6), "a": 0.3, "txt": ["Frout frout. Elle efface tout ce qui n'est pas fini.", "La peinture met sept secondes à sécher. Elle, elle repasse avant."]},
	]}
static func objectif(_m: Monde) -> String:
	if not Etat.fait("co_pt_1"): return "Finis le dessin du pont"
	if not Etat.fait("co_pli_1"): return "Tire la languette avec ta liane, et recule"
	if not Etat.fait("co_sec_1"): return "Arrête la gomme avec un dessin fini"
	return "Traverse la page"
static func gardien_soigne(_m: Monde) -> void: pass
static func parler(_m: Monde, _x: Mecanisme) -> Array: return []
