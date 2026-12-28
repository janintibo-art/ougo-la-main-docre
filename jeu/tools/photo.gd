extends Node
# Captures : godot res://tools/photo.tscn -- nom1 nom2 ...  (resultat dans captures/)
var j: Jeu
const VUES := {
	"titre": {}, "commandes": {},
	"depart": {"p": Vector3(0, 0, 63.5), "l": 0.35, "t": -0.6, "r": 9.0},
	"copie": {"p": Vector3(-0.5, 0, 59.2), "l": 0.5, "t": -0.5, "r": 8.0, "c": ["bloc"], "f": [["bloc", Vector3(-0.6, 0, 57.3)]]},
	"village": {"p": Vector3(1.5, 0, 21), "l": 0.3, "t": -0.45, "r": 13.0, "c": ["bloc", "feu", "tambour"], "vers": 3.0},
	"riviere": {"p": Vector3(-2, 0, -4.4), "l": 0.5, "t": -0.55, "r": 11.0, "c": ["bloc", "rondin"], "f": [["rondin", Vector3(-2, -0.87, -7)], ["rondin", Vector3(-2.3, -0.87, -10.8)]]},
	"dalles": {"p": Vector3(37, 0, 34), "l": 0.3, "t": -0.6, "r": 14.0, "c": ["bloc", "rondin"], "f": [["bloc", Vector3(37, 0.1, 26)]], "vers": 0.0},
	"plateau": {"p": Vector3(-38, 8.3, -36), "l": 0.9, "t": -0.35, "r": 14.0, "c": ["bloc", "ptero"], "vers": 2.2},
	"plane": {"p": Vector3(-29, 9.5, -42.5), "l": 2.4, "t": -0.3, "r": 10.0, "c": ["bloc", "ptero"], "vers": 2.0, "ptero": true},
	"camp": {"p": Vector3(30, 1, -24), "l": 0.3, "t": -0.45, "r": 11.0, "c": ["bloc", "raptounet"], "f": [["raptounet", Vector3(32, 1.2, -26)]]},
	"feux": {"p": Vector3(26, 0, -47), "l": 0.25, "t": -0.55, "r": 13.0, "c": ["bloc", "feu"], "f": [["feu", Vector3(23.5, 0.1, -47.2)], ["feu", Vector3(28.4, 0.1, -47.4)]], "att": 40},
	"blanc": {"p": Vector3(8, 0, -40), "l": 0.15, "t": -0.35, "r": 13.0, "c": ["bloc"], "faits": ["main_rouge", "main_jaune"], "vers": 3.14},
	"grotte_porte": {"p": Vector3(10, 0, -64), "l": 0.2, "t": -0.35, "r": 11.0, "c": ["bloc"], "faits": ["main_rouge", "main_jaune", "main_bleue"], "vers": 3.14},
	"libellule": {"p": Vector3(44, 0, -46), "l": 0.9, "t": -0.4, "r": 12.0, "c": ["bloc"]},
	"g_entree": {"reg": "grotte", "p": Vector3(0, 0, 47), "l": 0.3, "t": -0.55, "r": 11.0, "c": ["bloc", "champilampe"]},
	"g_noir": {"reg": "grotte", "p": Vector3(1, 0, 22), "l": 0.2, "t": -0.65, "r": 13.0, "c": ["bloc", "champilampe"], "f": [["champilampe", Vector3(-4.3, 0.1, 22.5)], ["champilampe", Vector3(4, 0.1, 21)]], "att": 90},
	"g_boss": {"reg": "grotte", "p": Vector3(1, 0, -34), "l": 0.2, "t": -0.5, "r": 13.0, "c": ["bloc", "champilampe"], "f": [["bloc", Vector3(0, 0.1, -37)]], "att": 60, "vers": 3.14},
	"carte": {"p": Vector3(1.5, 0, 21), "c": ["bloc"], "faits": ["main_rouge"], "ecran": "carte"},
	"roue": {"p": Vector3(1.5, 0, 21), "c": ["bloc", "rondin", "tambour", "feu", "champilampe", "raptounet", "mammouton", "ptero"], "ecran": "roue"},
	"apprend": {"p": Vector3(-3.0, 0, 16.6), "l": 0.4, "t": -0.45, "r": 8.0, "c": ["bloc", "tambour"], "apprend": "tambour", "vers": -2.4},
	"visage": {"p": Vector3(1.0, 0, 20.5), "l": 0.25, "t": -0.12, "r": 3.4, "c": ["bloc"], "vers": 0.35},
	"pip": {"p": Vector3(3.6, 0, 14.0), "l": 0.2, "t": -0.2, "r": 4.5, "c": ["bloc"], "vers": 2.6},
	"mammouton": {"p": Vector3(40.3, 1, -30.0), "l": 0.9, "t": -0.25, "r": 5.5, "c": ["raptounet"], "faits": ["camp"], "f": [["raptounet", Vector3(41.5, 1.2, -29)]], "vers": 2.4, "att": 40},
	"auroch": {"reg": "grotte", "p": Vector3(0, 0, -38.5), "l": 0.5, "t": -0.25, "r": 7.5, "c": ["bloc"], "att": 30, "vers": 3.14},
	"griffouille": {"p": Vector3(35, 1, -26.0), "l": 0.3, "t": -0.25, "r": 5.0, "c": ["raptounet"], "f": [["raptounet", Vector3(36, 1.2, -27)]], "vers": 2.8, "att": 40},
	"dessus": {"p": Vector3(0, 0, 8), "haut": 120.0},
	"porte_marais": {"p": Vector3(-62, 0, -20), "l": 1.3, "t": -0.35, "r": 11.0, "c": ["bloc"], "faits": ["auroch"], "vers": -1.6, "att": 60},
	"m_dessus": {"reg": "marais", "p": Vector3(22, 0, 12), "haut": 120.0},
	"m_dessus_bas": {"reg": "marais", "p": Vector3(22, 0, 12), "haut": 120.0, "basse": true},
	"m_entree": {"reg": "marais", "p": Vector3(52, 0, 7), "l": 1.25, "t": -0.32, "r": 10.0, "c": ["bloc", "filant"], "vers": -1.7, "f": [["filant", Vector3(43.5, -0.57, 7)]]},
	"m_village": {"reg": "marais", "p": Vector3(22, 0, 12.5), "l": 0.35, "t": -0.35, "r": 14.0, "c": ["bloc", "filant", "luciole"], "faits": ["lampe_n"], "vers": 0.4},
	"m_mangrove": {"reg": "marais", "p": Vector3(15.4, 0.4, -39.0), "l": 0.25, "t": -0.42, "r": 12.0, "c": ["bloc", "luciole"], "peint": "luciole", "att": 150, "vers": -2.5},
	"m_lampe": {"reg": "marais", "p": Vector3(4.5, 2.4, -58), "l": 0.35, "t": -0.12, "r": 12.0, "c": ["bloc", "luciole"], "faits": ["lampe_n"], "att": 60, "vers": 0.4},
	"m_grenouille": {"reg": "marais", "p": Vector3(-6.5, 0, 37.5), "l": 1.15, "t": -0.4, "r": 11.0, "c": ["bloc", "grenouille"], "vers": -1.3},
	"m_bassin": {"reg": "marais", "p": Vector3(-39.5, 0, 0), "l": 0.75, "t": -0.45, "r": 14.0, "c": ["bloc", "filant"], "vers": -2.4},
	"m_bassin_bas": {"reg": "marais", "p": Vector3(-42.5, -1.2, -11), "l": 0.75, "t": -0.5, "r": 13.0, "c": ["bloc", "filant"], "basse": true, "f": [["bloc", Vector3(-40.5, -1.2, -15)]], "vers": -2.4, "att": 60},
	"m_gueule": {"reg": "marais", "p": Vector3(-7.5, -1.2, 11), "l": 0.2, "t": -0.18, "r": 9.0, "c": ["bloc", "filant"], "basse": true, "faits": ["lampe_n", "lampe_s", "lampe_o"], "vers": 3.1, "att": 60},
	"m_chorale": {"reg": "marais", "p": Vector3(-44, 0, -52.4), "l": 0.25, "t": -0.35, "r": 9.0, "c": ["bloc", "filant"], "vers": 3.0},
	"m_tour": {"reg": "marais", "p": Vector3(63, 0, -40.5), "l": 0.2, "t": -0.12, "r": 12.0, "c": ["bloc", "luciole"], "peint": "luciole", "vers": 3.0, "att": 90},
	"m_yeux": {"reg": "marais", "p": Vector3(22, 0, 48), "l": 0.3, "t": -0.45, "r": 13.0, "c": ["bloc", "champilampe"], "f": [["champilampe", Vector3(17, 0.1, 48)]], "vers": 0.4, "att": 60},
	"v_dessus": {"reg": "ventre", "p": Vector3(0, 0, 45), "haut": 95.0},
	"v_bassin": {"reg": "ventre", "p": Vector3(1.5, 0, 28.5), "l": 0.2, "t": -0.5, "r": 11.0, "c": ["bloc", "filant"]},
	"v_tronc": {"reg": "ventre", "p": Vector3(0.4, 0, 17.6), "l": 0.25, "t": -0.32, "r": 10.0, "c": ["bloc", "filant"], "vers": 3.1, "f": [["filant", Vector3(0, -0.57, 14.5)]]},
	"v_tronc_bas": {"reg": "ventre", "p": Vector3(0, -1.2, 12.6), "l": 0.2, "t": -0.3, "r": 9.0, "c": ["bloc", "filant"], "basse": true, "vers": 3.1, "att": 60},
	"v_sous": {"reg": "ventre", "p": Vector3(0, -1.2, 8.6), "l": 0.1, "t": -0.55, "r": 11.0, "c": ["bloc", "filant"], "basse": true, "vers": 3.1, "att": 60},
	"v_massif": {"reg": "vallee", "p": Vector3(-38, 0, 14), "l": 1.3, "t": -0.3, "r": 13.0, "c": ["bloc", "tambour"], "vers": -1.6},
	"v_ecluse": {"reg": "ventre", "p": Vector3(-7.4, 0, -4), "l": 0.5, "t": -0.5, "r": 13.0, "c": ["bloc", "filant"], "vers": 2.6},
	"v_noir": {"reg": "ventre", "p": Vector3(14.5, 0.55, -36), "l": 0.5, "t": -0.5, "r": 12.0, "c": ["bloc", "grenouille", "luciole"], "peint": "luciole", "vers": 2.0, "att": 90},
	"v_boss": {"reg": "ventre", "p": Vector3(37, 0, 14.5), "l": 0.25, "t": -0.42, "r": 14.0, "c": ["bloc", "champilampe"], "vers": 3.0, "att": 110},
	"t_dessus": {"reg": "toundra", "p": Vector3(0, 0, 21), "haut": 120.0},
	"t_entree": {"reg": "toundra", "p": Vector3(1.0, 0, 49.6), "l": 0.35, "t": -0.35, "r": 11.0, "c": ["bloc", "glacon"], "vers": 3.0, "f": [["glacon", Vector3(0.6, -0.6, 45.6)]], "att": 40},
	"t_village": {"reg": "toundra", "p": Vector3(1.0, 0, 21.5), "l": 0.35, "t": -0.16, "r": 13.0, "c": ["bloc", "glacon"], "vers": 0.4},
	"t_aurore": {"reg": "toundra", "p": Vector3(1.0, 0, 22.5), "l": 0.2, "t": 0.02, "r": 11.0, "c": ["bloc", "glacon"], "vers": 0.4, "faits": ["cristal_v", "cristal_r", "cristal_b"]},
	"t_enclos": {"reg": "toundra", "p": Vector3(-7.6, 0, 26.0), "l": 1.2, "t": -0.3, "r": 8.0, "c": ["bloc", "glacon"], "vers": -1.0, "faits": ["gele_1", "gele_2"]},
	"t_lac": {"reg": "toundra", "p": Vector3(-41.5, 0, 12.5), "l": 0.25, "t": -0.42, "r": 12.0, "c": ["bloc", "glacon"], "vers": 3.1, "f": [["glacon", Vector3(-41.8, 0.1, 9.5)]]},
	"t_canal": {"reg": "toundra", "p": Vector3(-47.0, 0, 15.0), "l": 0.55, "t": -0.45, "r": 13.0, "c": ["bloc", "glacon"], "vers": -1.6},
	"t_porte": {"reg": "toundra", "p": Vector3(-57.0, 0, 15.5), "l": 1.3, "t": -0.25, "r": 10.0, "c": ["bloc", "glacon"], "vers": -1.6, "faits": ["cloche_a", "cloche_b"], "att": 80},
	"t_col": {"reg": "toundra", "p": Vector3(-14.6, 0, -18.2), "l": 0.6, "t": -0.3, "r": 11.0, "c": ["bloc", "feu"], "vers": 3.7, "att": 85},
	"t_mur": {"reg": "toundra", "p": Vector3(-24.6, 0, -33.4), "l": -0.7, "t": -0.3, "r": 11.0, "c": ["bloc", "feu"], "vers": 2.2, "f": [["feu", Vector3(-22.6, 0.1, -34.9)], ["bloc", Vector3(-23.7, 0.1, -36.4)]], "att": 20},
	"t_rose": {"reg": "toundra", "p": Vector3(-39.6, 0, -55.5), "l": 1.2, "t": -0.12, "r": 11.0, "c": ["bloc", "chouette"], "vers": -1.7, "f": [["chouette", Vector3(-41.2, 0.1, -55.8)]], "att": 20},
	"t_sommet": {"reg": "toundra", "p": Vector3(55.6, 17.6, -58.6), "l": 3.0, "t": -0.42, "r": 11.0, "c": ["bloc", "traineau"], "vers": 0.0, "f": [["traineau", Vector3(56, 17.6, -55.4)]]},
	"t_saut": {"reg": "toundra", "p": Vector3(56, 8.6, -7.0), "l": 2.6, "t": -0.3, "r": 13.0, "c": ["bloc", "traineau"], "vers": 0.0},
	"t_congere": {"reg": "toundra", "p": Vector3(56, 5.2, 21.0), "l": 3.3, "t": -0.3, "r": 9.0, "c": ["bloc", "traineau"], "vers": 0.0},
	"t_bleu": {"reg": "toundra", "p": Vector3(54.6, 4.3, 36.5), "l": 3.2, "t": -0.12, "r": 9.0, "c": ["bloc", "traineau"], "vers": 0.3, "faits": ["mur_neige"]},
	"t_carillon": {"reg": "toundra", "p": Vector3(11.0, 0, -26.5), "l": -0.35, "t": -0.6, "r": 15.0, "c": ["bloc", "glacon"], "vers": 3.1},
	"t_camp": {"reg": "toundra", "p": Vector3(23, 0, 17.0), "l": -0.6, "t": -0.35, "r": 10.0, "c": ["bloc", "feu"], "vers": 2.0, "f": [["bloc", Vector3(25.0, 0.1, 16.2)]], "att": 30},
	"t_gele": {"reg": "toundra", "p": Vector3(25.4, 0, 63.5), "l": -0.5, "t": -0.3, "r": 8.0, "c": ["bloc", "feu"], "vers": 1.6, "f": [["feu", Vector3(26.8, 0.1, 64.2)]], "att": 20},
	"t_glacier": {"reg": "toundra", "p": Vector3(13, 0, -54), "l": 0.15, "t": -0.02, "r": 11.0, "c": ["bloc", "glacon"], "vers": 3.1, "faits": ["cristal_v", "cristal_r", "cristal_b"], "att": 60},
	"porte_toundra": {"p": Vector3(-35, 0, -60), "l": 0.2, "t": -0.3, "r": 11.0, "c": ["bloc"], "faits": ["cerf"], "vers": 3.1, "att": 60},
	"i_dessus": {"reg": "glacier", "p": Vector3(0, 0, 45), "haut": 95.0},
	"i_salle": {"reg": "glacier", "p": Vector3(1.0, 0, 27.5), "l": 0.3, "t": -0.6, "r": 13.0, "c": ["bloc", "glacon"], "vers": 3.1},
	"i_piste": {"reg": "glacier", "p": Vector3(36, 9.1, 31.5), "l": 0.25, "t": -0.4, "r": 11.0, "c": ["bloc", "traineau"], "vers": 3.1, "f": [["traineau", Vector3(36, 9.0, 28.8)]]},
	"i_dalle": {"reg": "glacier", "p": Vector3(35, 0, -31.5), "l": 0.2, "t": -0.4, "r": 12.0, "c": ["bloc", "chouette"], "vers": 3.1, "f": [["bloc", Vector3(36, 0.1, -34.5)]]},
	"i_rideau": {"reg": "glacier", "p": Vector3(33.5, 0, -33.0), "l": 0.3, "t": -0.1, "r": 9.0, "c": ["bloc", "chouette"], "vers": 3.1, "att": 60},
	"t_balcon": {"reg": "toundra", "p": Vector3(33, 0, 41), "l": -1.2, "t": -0.12, "r": 12.0, "c": ["bloc"], "vers": 1.4, "att": 20},
	"t_creux": {"reg": "toundra", "p": Vector3(56, 4.3, 36), "l": 1.75, "t": -0.35, "r": 11.0, "c": ["bloc"], "vers": -1.6, "att": 20},
	"t_canal2": {"reg": "toundra", "p": Vector3(-48.6, 0, 17), "l": 0.75, "t": -0.45, "r": 11.0, "c": ["glacon"], "vers": 3.9, "att": 20},
	"i_boss": {"reg": "glacier", "p": Vector3(2.5, 0, -30), "l": 0.9, "t": -0.3, "r": 13.0, "c": ["bloc", "glacon"], "vers": -2.0, "att": 150},
	"f_dessus": {"reg": "foret", "p": Vector3(0, 0, 13), "haut": 120.0},
	"f_entree": {"reg": "foret", "p": Vector3(-48.4, 0, 14), "l": -1.0, "t": -0.42, "r": 10.0, "c": ["bloc", "lianepont"], "vers": 1.57, "peint": "lianepont", "att": 40},
	"f_village": {"reg": "foret", "p": Vector3(-13, 0, 14.5), "l": 0.5, "t": -0.12, "r": 12.0, "c": ["bloc", "lianepont"], "vers": 0.4},
	"f_terrasse": {"reg": "foret", "p": Vector3(-18.7, 7.6, 11.2), "l": -0.9, "t": -0.4, "r": 9.0, "c": ["bloc", "lianepont"], "vers": 0.5},
	"f_escalier": {"reg": "foret", "p": Vector3(-21, 0.4, 12.4), "l": -0.4, "t": -0.3, "r": 13.0, "c": ["bloc", "lianepont"], "vers": 1.5},
	"f_cache": {"reg": "foret", "p": Vector3(-21.6, 0.1, 4.6), "l": 0.05, "t": -0.45, "r": 9.0, "c": ["bloc", "lianepont"], "vers": 2.6},
	"f_dessous": {"reg": "foret", "p": Vector3(-19.4, 3.0, 9.6), "l": 0.9, "t": -0.75, "r": 9.0, "c": ["bloc", "lianepont"], "vers": 2.0},
	"f_tronc": {"reg": "foret", "p": Vector3(4, 0.2, -6), "l": 0.5, "t": -0.4, "r": 12.0, "c": ["bloc", "lianepont"], "vers": 3.1},
	"f_jardin": {"reg": "foret", "p": Vector3(-24.5, 0, -21.5), "l": 0.25, "t": 0.0, "r": 10.0, "c": ["bloc", "graine"], "vers": 3.6, "f": [["graine", Vector3(-26, 0.05, -25)]]},
	"f_souche": {"reg": "foret", "p": Vector3(6, 0, 44.6), "l": 3.6, "t": -0.22, "r": 13.0, "c": ["bloc", "lianepont", "scarabee"], "vers": 0.0, "peint": "lianepont", "att": 40},
	"f_mere": {"reg": "foret", "p": Vector3(33, 0, -24), "l": 0.12, "t": 0.02, "r": 9.0, "c": ["bloc", "lianepont"], "vers": 3.1},
	"f_mere_eveil": {"reg": "foret", "p": Vector3(34, 0, -26), "l": 0.0, "t": 0.02, "r": 9.0, "c": ["bloc", "lianepont"], "vers": 3.1, "faits": ["fleur_n", "fleur_s", "fleur_e", "cerf"]},
	"f_fleur": {"reg": "foret", "p": Vector3(4.5, 9, 55.8), "l": 3.5, "t": -0.12, "r": 8.0, "c": ["bloc", "scarabee"], "vers": 0.4, "faits": ["fleur_s"]},
	"f_oeil": {"reg": "foret", "p": Vector3(40, 0, 12.5), "l": 0.25, "t": 0.03, "r": 9.0, "c": ["bloc", "graine"], "vers": 3.6},
	"f_totems": {"reg": "foret", "p": Vector3(30, 0, 33.6), "l": 0.3, "t": -0.4, "r": 9.0, "c": ["bloc", "graine"], "vers": 3.1},
	"f_grignotes": {"reg": "foret", "p": Vector3(33, 0, 45), "l": -2.5, "t": -0.35, "r": 9.0, "c": ["bloc", "raptounet"], "vers": 0.7, "f": [["bloc", Vector3(35.5, 0.1, 47.5)]], "att": 60},
	"f_porte": {"p": Vector3(61, 0, -24), "l": -1.3, "t": -0.35, "r": 11.0, "c": ["bloc"], "faits": ["salamandre"], "vers": 1.6, "att": 60},
	"f_est": {"reg": "foret", "p": Vector3(46, 0, 9.5), "l": -1.3, "t": -0.2, "r": 13.0, "c": ["bloc", "lianepont", "graine"], "vers": 1.57},
	"f_crique": {"reg": "foret", "p": Vector3(-46.4, -3.0, -47), "l": 0.9, "t": -0.4, "r": 12.0, "c": ["bloc", "filant"], "vers": -2.4, "f": [["filant", Vector3(-46.4, -3.2, -47)]]},
	"f_racine": {"reg": "foret", "p": Vector3(38.6, 2.6, -34.6), "l": 0.9, "t": -0.4, "r": 8.0, "c": ["bloc"], "vers": -1.6},
	"f_colle": {"reg": "foret", "p": Vector3(-4, 0.2, 2.6), "l": 0.0, "t": -0.55, "r": 9.0, "c": ["bloc", "lianepont"], "vers": 1.0},
	"f_bas": {"reg": "foret", "p": Vector3(-18.7, 7.6, 11.2), "l": -0.9, "t": 0.0, "r": 8.0, "c": ["bloc", "lianepont"], "vers": 0.5},
	"f_roue": {"reg": "foret", "p": Vector3(-12, 0, 14), "c": ["bloc", "rondin", "tambour", "feu", "champilampe", "raptounet", "mammouton", "ptero", "filant", "grenouille", "luciole", "lianepont", "scarabee", "graine"], "vie": 12, "ecran": "roue", "sel": 13},
	"f_vie": {"reg": "foret", "p": Vector3(-12, 0, 14), "c": ["bloc", "graine"], "vie": 12, "faits": ["fleur_n", "fleur_s", "fleur_e", "cerf"]},
	"f_nid": {"reg": "foret", "p": Vector3(13, 10.2, -58), "l": 0.9, "t": -0.35, "r": 9.0, "c": ["bloc"], "vers": 3.0},
	"f_carte": {"reg": "foret", "p": Vector3(-12, 0, 14), "c": ["bloc"], "faits": ["vu_marais", "vu_foret", "fleur_n"], "ecran": "carte"},
	"a_dessus": {"reg": "arbre", "p": Vector3(0, 0, 45), "haut": 95.0},
	"a_puits": {"reg": "arbre", "p": Vector3(1.5, 0, 26.5), "l": 0.2, "t": -0.35, "r": 11.0, "c": ["bloc", "graine"], "vers": 3.0},
	"a_lac": {"reg": "arbre", "p": Vector3(0, 7.65, 1.8), "l": 0.3, "t": -0.45, "r": 11.0, "c": ["bloc", "lianepont"], "vers": 3.14, "peint": "lianepont", "att": 40},
	"a_salle": {"reg": "arbre", "p": Vector3(30, 0, -31), "l": 0.3, "t": -0.45, "r": 13.0, "c": ["bloc", "raptounet"], "vers": 3.0, "att": 40},
	"a_boss": {"reg": "arbre", "p": Vector3(33, 0, 17), "l": 0.15, "t": -0.38, "r": 13.0, "c": ["bloc", "graine"], "vers": 3.14, "att": 70},
	"m_carte": {"reg": "marais", "p": Vector3(22, 0, 12), "c": ["bloc"], "faits": ["vu_marais", "lampe_n"], "ecran": "carte"},
	"a_perche": {"reg": "arbre", "p": Vector3(31.2, 0, -5.2), "l": 0.35, "t": -0.12, "r": 9.5, "c": ["bloc", "graine"], "vers": 2.4, "faits": ["porte_a"], "att": 80, "perche": Vector3(33.6, 0, -8.4)},
	"f_grimpe": {"reg": "foret", "p": Vector3(6, 0, 44), "l": 3.75, "t": -0.22, "r": 9.0, "c": ["bloc", "lianepont", "scarabee"], "vers": 0.0, "peint": "lianepont", "att": 34, "grimpe": true},
	"f_graine": {"reg": "foret", "p": Vector3(-26, 0.6, -24.6), "l": 0.5, "t": -0.25, "r": 11.0, "c": ["bloc", "lianepont", "graine"], "vers": 3.14, "att": 110, "f": [["graine", Vector3(-26, 0, -24.6)]]},
	"m_roue": {"reg": "marais", "p": Vector3(22, 0, 12), "c": ["bloc", "rondin", "tambour", "feu", "champilampe", "raptounet", "mammouton", "ptero", "filant", "grenouille", "luciole"], "ecran": "roue"},
}
func _ready() -> void:
	Engine.max_fps = 0; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Etat.fichier = "user://essai.json"; AudioServer.set_bus_mute(0, true)
	j = load("res://jeu.tscn").instantiate(); add_child(j)
	for n in OS.get_cmdline_user_args():
		if not VUES.has(n): continue
		var v: Dictionary = VUES[n]
		if n == "titre" or n == "commandes":
			if n == "commandes": j.commandes()
			await images(40); await photo(n); continue
		Etat.neuf()
		for f in v.get("faits", []): Etat.faire(f)
		for c in v.get("c", []): Etat.apprendre(c)
		if v.has("vie"): Etat.vie_max = v.vie; Etat.vie = v.vie - 1; Etat.ocre_max = 7
		j.charger(v.get("reg", "vallee"), v.p); j.hud.ecran = ""; j.joue = true; j.heros.bloque = false; j.hud.avis_t = 0; j.heros.corps.rotation.y = v.get("vers", PI); j.lacet = v.get("l", 0.3); j.tangage = v.get("t", -0.5); j.recul = v.get("r", 9.0); j.recul_vu = j.recul
		for f in v.get("f", []): var o := j.monde.creer_copie(f[0], f[1], PI if f[0] != "rondin" else 0.05); j.heros.copies.append(o)
		if v.get("basse"): j.monde.maree_vite(true)
		if v.has("peint"): Etat.choisi = Etat.connus.find(v.peint); await images(8); j.heros.peindre()
		if v.get("ptero"): j.heros.peindre(); j.heros.set_physics_process(true)
		if v.has("perche"): await images(12); var gr: Objet = j.monde.creer_copie("graine", v.perche, 0.0); j.heros.copies.append(gr); j.monde.boss.global_position = v.perche; await images(2); j.monde.boss._soulever(gr); j.monde.boss.corps.rotation.y = -0.6
		if v.has("grimpe"): await images(10); var sc: Objet = j.monde.creer_copie("scarabee", Vector3(6, 0.2, 50.6), 0.0); j.heros.copies.append(sc); await images(2); sc._agripper(get_tree().get_nodes_in_group("ecorce")[0], 0.0)
		if v.has("apprend"): j.hud.carte_empreinte(v.apprend)
		await images(v.get("att", 26) if not v.get("ptero") else 14)
		if v.has("ecran"): j.hud.ecran = v.ecran; j.hud.sel = v.get("sel", 3); await images(3)
		if v.has("haut"): j.cam.far = 500; j.set_process(false); j.cam.global_position = Vector3(0, v.haut, 95); j.cam.look_at(Vector3(0, 0, 6)); j.hud.visible = false; await images(3)
		await photo(n); j.set_process(true); j.hud.visible = true
	print("FPS ", Engine.get_frames_per_second()); get_tree().quit()
func images(n: int) -> void: for i in n: await get_tree().process_frame
func photo(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("res://../captures/%s%s.jpg" % [OS.get_environment("PREFIXE"), n], 0.9); print("PHOTO ", n)
