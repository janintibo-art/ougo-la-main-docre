extends RefCounted
# Region 7 : les Falaises des Pteroplumes. Des colonnes rayees plantees dans une mer de nuages qui rend toujours ce qui tombe. « Le vent emporte ce qui est leger. Ce qui est lourd le fait monter. »
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Falaises des Ptéroplumes", "taille": 160.0, "pas": 0.5, "base": -11.0, "houle": 0.30, "eau": -8.0, "voiles": true, "nues": true, "voile_dit": "Colle-doigts ! La main d'Ougo reste accrochée.", "depart": Vector3(66, 0, 48), "musique": "falaises", "musique_fin": "falaises_fin", "bord": 73.0, "palette": "falaises", "nichoir": V.call(14.8, 32.4),
	"blancs": [[V.call(-55, 22), 14.0, "fa_vent_m"], [V.call(12, -54), 14.0, "fa_vent_d"], [V.call(-30, 66), 14.0, "fa_vent_s"]],
	"buts": [["fa_vent_m", "plume", "#ff6f61"], ["fa_vent_d", "plume", "#ffd93b"], ["fa_vent_s", "plume", "#35c9c0"]], "buts_finis": "Les trois vents se tressent au nord-est du village. Prends des plumes et suis-les !",
	"carte": {"mots": [[V.call(61, 48), "Le Balcon"], [V.call(12, 26), "Nid-sur-Nid"], [V.call(-46, 24), "Les Marches"], [V.call(12, -49), "La Tour"], [V.call(-32, 72), "La Plage"], [V.call(54, -40), "Le Grand Perchoir"], [V.call(-16, 47), "Le Boudeur"], [V.call(38, 14), "Le Balancier"]],
		"buts": [["fa_vent_m", V.call(-57, 22), "#ff6f61"], ["fa_vent_d", V.call(17, -55), "#ffd93b"], ["fa_vent_s", V.call(-21, 67), "#35c9c0"]]},
	"formes": [
		["aire", V.call(61, 48), V.call(13, 8), 0.0], ["boite", V.call(77, 48), V.call(6.5, 9), 6.5], ["couloir", V.call(62, 48), V.call(69.4, 48), 2.6, 0.0],
		["aire", V.call(43, 48), V.call(5, 9), 11.0], ["aire", V.call(33, 48), V.call(4.5, 5), 0.0], ["couloir", V.call(50, 48), V.call(35, 48), 1.8, 0.0], ["couloir", V.call(36, 46), V.call(23, 33), 2.4, 0.0], ["fosse", V.call(12, 26), 14.0, 0.0],
		["couloir", V.call(-1, 26), V.call(-15, 26), 2.2, 0.0], ["aire", V.call(-22, 26), V.call(8, 8), 0.0], ["aire", V.call(-38, 26), V.call(8.6, 9), 5.0], ["aire", V.call(-55, 22), V.call(9, 9), 10.0],
		["couloir", V.call(12, 13), V.call(12, 1), 2.2, 0.0], ["aire", V.call(12, -6), V.call(9, 8), 0.0], ["aire", V.call(12, -31), V.call(9, 7.5), 0.0], ["aire", V.call(12, -53), V.call(9, 7.5), 5.0], ["aire", V.call(-8, -53), V.call(5, 5), 4.0],
		["couloir", V.call(3, 37), V.call(-8, 47), 2.2, 0.0], ["aire", V.call(-30, 66), V.call(22.6, 6), -5.0], ["aire", V.call(-16, 52.5), V.call(10, 8.5), 0.0], ["aire", V.call(-27, 55), V.call(7, 6), 11.0], ["couloir", V.call(-19, 55), V.call(-30, 55), 1.7, 0.0],
		["aire", V.call(-58, 67), V.call(6, 5), 0.6],
		["couloir", V.call(23, 20), V.call(33, 12), 2.2, 0.0], ["aire", V.call(38, 10), V.call(8, 6), 0.0], ["couloir", V.call(40, 5), V.call(42, -12), 2.2, 0.0], ["fosse", V.call(42, -17.5), 7.0, 0.0], ["aire", V.call(54, -40), V.call(16, 16), 13.5],
		["place", V.call(12, 26), 8.0], ["place", V.call(42, -17.5), 4.0], ["chemin", [V.call(69, 48), V.call(33, 48)], 1.3], ["chemin", [V.call(35, 46), V.call(22, 32), V.call(14, 27)], 1.2], ["chemin", [V.call(6, 26), V.call(-20, 26)], 1.2], ["chemin", [V.call(12, 18), V.call(12, -8)], 1.2], ["chemin", [V.call(6, 33), V.call(-8, 47), V.call(-12, 52)], 1.2], ["chemin", [V.call(18, 23), V.call(33, 12), V.call(40, 5), V.call(42, -14)], 1.2], ["chemin", [V.call(48, -32), V.call(54, -48)], 1.2],
	],
	"decor": {"pinpenche": 34, "rocstrate": 24, "touffeplume": 60, "pissenlit": 260, "herbelongue": 1700},
	"libre": [[V.call(66, 48), 5.0], [V.call(62, 43), 2.0], [V.call(58, 43), 3.5], [V.call(52, 48), 5.0], [V.call(50.4, 51.6), 3.0], [V.call(64, 45), 2.0], [V.call(63, 52.6), 3.0], [V.call(66, 54), 4.5], [V.call(59, 54), 2.5], [V.call(42, 48), 4.0], [V.call(33, 48), 7.0], [V.call(29, 39), 3.0], [V.call(12, 26), 13.5], [V.call(-8, 26), 4.0], [V.call(-22, 30.5), 5.0], [V.call(-26, 30.5), 3.0], [V.call(-26, 21), 4.0], [V.call(-21, 22), 3.0], [V.call(-22, 26), 3.0],
		[V.call(-34, 21), 5.0], [V.call(-40, 26), 7.0], [V.call(-40, 29.8), 2.0], [V.call(-57, 22), 7.0], [V.call(-49, 22), 4.0], [V.call(-49, 15.5), 4.0], [V.call(12, 6), 3.0], [V.call(12, -6), 5.0], [V.call(8, -11), 4.5], [V.call(17, -11), 4.0], [V.call(8, -26), 4.5], [V.call(17, -26), 4.0], [V.call(12, -34), 5.0], [V.call(12, -47), 4.5], [V.call(17, -55), 5.5], [V.call(6, -53), 5.5], [V.call(-8, -53), 6.0],
		[V.call(-12, 52), 7.0], [V.call(-20, 55), 4.0], [V.call(-28, 55), 4.0], [V.call(-21, 67), 5.0], [V.call(-11, 68), 5.0], [V.call(-32, 68), 5.0], [V.call(-45, 67), 7.0], [V.call(-54, 67), 5.0], [V.call(38, 11), 8.0], [V.call(41, -4), 4.0], [V.call(42, -17.5), 7.0], [V.call(48, -30), 5.0], [V.call(54, -47), 9.0], [V.call(54, -38), 4.0], [V.call(42, -28), 4.0], [V.call(60, -52), 4.0], [V.call(64, -30), 2.0]],
	"objets": [
		{"g": "nuees", "n": 34, "lim": 98.0, "colonnes": 11},
		# 1. le Balcon : le petit vent oublie
		{"g": "passage", "id": "fa_retour", "p": V.call(71, 48), "a": -PI / 2, "vers": "vallee", "mains": 0, "entrer": "Retourner dans la Vallée des Fougères", "arrive": Vector3(-66.5, 0, 57), "cap": PI / 2},
		{"g": "courant", "p": V.call(62, 43), "a": -PI / 2, "apprend": "eventail", "danse": true}, {"g": "decor", "m": "rocstrate", "p": V.call(55, 43), "a": 0.4, "r": 1.0, "dur": true}, {"g": "panneau", "p": V.call(65, 45.2), "a": -0.5, "txt": ["Le vent emporte ce qui est léger.", "La suite est gravée plus loin. Le graveur avait le vertige."]},
		{"g": "moulinet", "id": "fa_moulin_1", "p": V.call(50.4, 51.6), "y": 1.3, "a": PI / 2, "pied": true, "perles": Vector3(42.4, 3.6, 48)}, {"g": "porte", "id": "fa_porte_1", "p": V.call(42, 48), "a": PI / 2, "cond": ["fa_moulin_1"]}, {"g": "oisillon", "id": "fa_oisillon_1", "p": V.call(50.5, 42), "y": 0.5}, {"g": "ambre", "p": V.call(58, 49.6)},
		{"g": "decor", "m": "chaussettevent", "p": V.call(68, 43), "r": 0.1, "a": -0.6}, {"g": "decor", "m": "nidpetit", "p": V.call(70, 52.8), "r": 0.0, "a": 0.8},
		# 9. la pierre qui danse
		{"g": "courant", "p": V.call(59, 54), "a": PI / 2}, {"g": "galet", "m": "bloc", "p": V.call(68.3, 54), "leve": 5.6, "oeuf": true, "sauf": "fa_boite_p"}, {"g": "chardon", "p": V.call(68.3, 54), "y": 2.6, "bas": true, "a": -PI / 2}, {"g": "boitelettres", "id": "fa_boite_p", "p": V.call(68.3, 54), "t": V.call(2.8, 2.8)}, {"g": "oeuf", "id": "fa_oeuf_pierre", "don": "ocre", "p": V.call(63.5, 51.3), "a": 0.4, "cond": ["fa_boite_p"]}, {"g": "panneau", "p": V.call(60.6, 51.2), "a": 0.2, "txt": ["Elle danse, elle danse.", "Personne ne lui a dit qu'on pouvait s'arrêter."]},
		# 2. le premier envol
		{"g": "courant", "p": V.call(30.5, 49.5), "a": atan2(-17.1, -11.9), "l": 20.0}, {"g": "foin", "p": V.call(13.4, 37.6)}, {"g": "perchoir", "p": V.call(35.4, 51.4), "a": -2.0}, {"g": "panneau", "p": V.call(33.2, 52.0), "a": PI, "txt": ["À pied, le vent te décoiffe.", "Avec des plumes, il t'emporte."]}, {"g": "ambre", "p": V.call(34, 44.2)},
		# Nid-sur-Nid
		{"g": "girouette", "p": V.call(12, 26)}, {"g": "voyage", "id": "fa_village", "p": V.call(3.6, 20), "a": 0.9}, {"g": "pnj", "m": "vertige", "nom": "Tonton Vertige", "p": V.call(8.4, 22.6), "a": 0.8, "id": "fa_vertige"}, {"g": "pnj", "m": "ficelle", "nom": "Ficelle", "p": V.call(16.4, 22.8), "a": -0.6, "id": "fa_ficelle"}, {"g": "pnj", "m": "ploum", "nom": "Ploum", "p": V.call(12.6, 31), "a": 2.8, "id": "fa_ploum"}, {"g": "virgule", "nom": "Virgule", "p": V.call(14.8, 32.4), "a": 2.6, "id": "fa_virgule"},
		{"g": "decor", "m": "nidmaison", "p": V.call(3.2, 14.6), "a": 0.75, "r": 2.0, "lum": "#ffc46a", "lum_y": 1.4}, {"g": "decor", "m": "nidmaison", "p": V.call(20.4, 15.8), "a": -0.7, "r": 2.0, "lum": "#ffc46a", "lum_y": 1.4}, {"g": "decor", "m": "nidmaison", "p": V.call(22.6, 28.4), "a": -1.6, "r": 2.0, "s": 0.9, "lum": "#ffc46a", "lum_y": 1.4}, {"g": "decor", "m": "nidmaison", "p": V.call(1.6, 31.4), "a": 1.9, "r": 2.0, "s": 0.85},
		{"g": "decor", "m": "tablevents", "p": V.call(17.6, 25.2), "a": -1.4, "r": 0.7}, {"g": "decor", "m": "lampeplume", "p": V.call(6.2, 28.6), "a": 1.2, "r": 0.15, "lum": "#ffc88a", "lum_y": 2.0}, {"g": "decor", "m": "lampeplume", "p": V.call(17.8, 27.8), "a": -1.2, "r": 0.15, "lum": "#ffc88a", "lum_y": 2.0},
		{"g": "corde", "n": 1, "m": "pontcorde", "p": V.call(8.4, 17.4), "a": 0.1}, {"g": "corde", "n": 2, "m": "pontcorde", "p": V.call(20.6, 24.4), "a": 1.5}, {"g": "corde", "n": 3, "m": "pontcorde", "p": V.call(7.6, 34.2), "a": -0.5}, {"g": "corde", "n": 1, "m": "filetcorde", "p": V.call(15.6, 15.0)}, {"g": "corde", "n": 2, "m": "filetcorde", "p": V.call(0.6, 24.0)}, {"g": "corde", "n": 3, "m": "filetcorde", "p": V.call(18.8, 35.2)},
		{"g": "chaussette", "p": V.call(9.2, 14.8), "a": 0.6}, {"g": "chaussette", "p": V.call(24.0, 23.4), "a": 1.0, "s": 1.2}, {"g": "chaussette", "p": V.call(4.4, 36.0), "a": 0.4}, {"g": "source", "id": "feu", "p": V.call(6.6, 25.4)}, {"g": "ambre", "p": V.call(12, 9)}, {"g": "kite", "id": "fa_kite_1", "p": V.call(21, 33), "a": -0.8},
		# 3. un caillou dans le vent
		{"g": "courant", "p": V.call(-16, 30.5), "a": -PI / 2}, {"g": "moulinet", "id": "fa_moulin_2", "p": V.call(-22, 30.5), "y": 4.4, "pied": true}, {"g": "panneau", "p": V.call(-18, 27.6), "a": 0.4, "txt": ["Le vent emporte ce qui est léger.", "Ce qui est lourd le fait monter."]}, {"g": "kite", "id": "fa_kite_2", "p": V.call(-16.4, 19.6), "a": 0.4}, {"g": "ambre", "p": V.call(-28, 32.6)},
		# 4. les Marches du Matin
		{"g": "courant", "p": V.call(-22, 21), "a": -PI / 2, "danse": true}, {"g": "perchoir", "p": V.call(-22.6, 23.8), "a": -1.2}, {"g": "panneau", "p": V.call(-25.4, 24.2), "a": 0.8, "txt": ["Sans vent, les ailes ne font que descendre.", "Le vent, lui, ne sait pas redescendre."]}, {"g": "ambre", "p": V.call(-32, 18.6)}, {"g": "oisillon", "id": "fa_oisillon_2", "p": V.call(-35, 33.4), "y": 0.5},
		{"g": "moulinet", "id": "fa_moulin_3", "p": V.call(-45.2, 26), "h": 5.0, "y": 4.4, "a": PI / 2}, {"g": "perchoir", "p": V.call(-38, 29.8), "a": -1.0}, {"g": "courant", "p": V.call(-40.6, 30.4), "a": -PI / 2, "cond": ["fa_vent_m"]}, {"g": "cagevent", "id": "fa_vent_m", "p": V.call(-57, 22), "a": PI / 2, "cond": ["fa_moulin_2", "fa_moulin_3"], "fils": [Vector3(-22, 4.4, 30.5), Vector3(-45.2, 9.4, 26)]}, {"g": "perchoir", "p": V.call(-48.6, 18.4), "a": 0.8}, {"g": "ambre", "p": V.call(-62, 29)},
		{"g": "grandvent", "c": "#ff6f61", "cond": ["fa_vent_m"], "pts": [Vector3(-53, 12.4, 22), Vector3(-44, 12.4, 22), Vector3(-36, 9, 22), Vector3(-20, 5, 24), Vector3(2, 1.8, 26)]},
		# la course du Fil du Vent
		{"g": "course", "id": "fa_course", "p": V.call(-49, 15.5), "a": PI / 2, "temps": 12.0, "air": true, "cond": ["fa_vent_m"], "pts": [Vector3(-40, 9.7, 15), Vector3(-30, 8.0, 16.5), Vector3(-20, 6.3, 14), Vector3(-10, 4.5, 17), Vector3(1, 2.6, 19.5)]}, {"g": "oeuf", "id": "fa_oeuf_course", "don": "ambres", "p": V.call(-52.4, 14.6), "a": 0.4, "cond": ["fa_course"]}, {"g": "panneau", "p": V.call(-50.6, 17.4), "a": 0.9, "txt": ["Le Fil du Vent ! Cinq anneaux, douze secondes.", "Laisse-toi tomber, mais joliment."]},
		# 5. le nuage qui s'ennuyait
		{"g": "courant", "p": V.call(8, -12.4), "a": PI, "l": 14.0}, {"g": "nuagesauvage", "p": V.call(8, -15.2), "h": -0.55, "a": PI, "apprend": "nuagedodu"}, {"g": "courant", "p": V.call(17, -25.2), "a": 0.0, "l": 14.0}, {"g": "nuagesauvage", "p": V.call(17, -22), "h": -0.55, "a": 0.0, "apprend": "nuagedodu"}, {"g": "ambre", "p": V.call(5.5, -1)}, {"g": "kite", "id": "fa_kite_3", "p": V.call(18.4, -2), "a": -0.6}, {"g": "panneau", "p": V.call(5.2, -9.4), "a": 0.6, "txt": ["Attention au nuage : il bâille.", "Ce n'est pas qu'il est fatigué. C'est qu'il est tout seul."]},
		{"g": "moulinet", "id": "fa_moulin_4", "p": V.call(12, -44.1), "h": 0.0, "y": 3.6, "couchee": true}, {"g": "panneau", "p": V.call(16, -33.4), "a": 0.3, "txt": ["Il attend toujours quelqu'un.", "Il dit que c'est plus joli à deux."]}, {"g": "ambre", "p": V.call(19, -36.4)}, {"g": "oisillon", "id": "fa_oisillon_3", "p": V.call(8, -35.6), "y": 4.4},
		# 6. le feu qui voyage
		{"g": "decor", "m": "vasquehaute", "p": V.call(-8, -53), "r": 0.0, "a": 0.0}, {"g": "brasero", "id": "fa_vasque", "fait": "fa_vasque", "cercle": ["fa_vasque"], "p": V.call(-8, -53), "h": 5.0, "loin": 2.4}, {"g": "butvent", "fait": "fa_vasque", "p": V.call(-6.5, -53), "y": 1.0}, {"g": "filet", "p": V.call(-8, -53), "r": 3.2, "haut": 6.0}, {"g": "source", "id": "feu", "p": V.call(8, -57.6)}, {"g": "cagevent", "id": "fa_vent_d", "p": V.call(17, -55), "a": -0.55, "cond": ["fa_moulin_4", "fa_vasque"], "fils": [Vector3(12, 3.6, -44.1), Vector3(-8, 5.8, -53)]},
		{"g": "panneau", "p": V.call(6.4, -48.6), "a": 0.3, "txt": ["Les filets arrêtent les doigts.", "Le feu n'a pas de doigts."]}, {"g": "decor", "m": "feudenuage", "p": V.call(7.7, -48.2), "a": 0.3, "r": 0.4}, {"g": "perchoir", "p": V.call(14, -50), "a": 0.4}, {"g": "ambre", "p": V.call(5.5, -59)},
		{"g": "grandvent", "c": "#ffd93b", "cond": ["fa_vent_d"], "pts": [Vector3(14.5, 7.2, -51), Vector3(14.5, 6.7, -44), Vector3(14.5, 5, -30), Vector3(14.5, 3.5, -6), Vector3(12.6, 1.8, 13)]},
		# 7. le Boudeur
		{"g": "courant", "p": V.call(-10, 55), "a": -PI / 2, "l": 22.0}, {"g": "galet", "p": V.call(-20.6, 55), "a": PI / 2}, {"g": "filet", "p": V.call(-26.75, 55), "t": V.call(10.3, 5.0), "haut": 16.0, "vis": 11.0, "faces": [1]}, {"g": "moulinet", "id": "fa_moulin_5", "p": V.call(-28.4, 55), "y": 1.3, "a": PI / 2, "pied": true}, {"g": "decor", "m": "nidpetit", "p": V.call(-12, 47.4), "r": 0.0, "s": 1.7}, {"g": "source", "id": "oeufballon", "p": V.call(-12, 47.4), "a": 0.4}, {"g": "decor", "m": "caillouballon", "p": V.call(-10.4, 46.6), "a": 0.6, "r": 0.0}, {"g": "panneau", "p": V.call(-15.4, 50.4), "a": 0.4, "txt": ["Il est lourd parce qu'il boude.", "Ou l'inverse."]}, {"g": "kite", "id": "fa_kite_4", "p": V.call(-8.6, 50.4), "a": -0.6}, {"g": "ambre", "p": V.call(-23.5, 46.6)},
		# 8. la Plage des Nuages et le ballon facteur
		{"g": "courant", "p": V.call(-11, 70.6), "a": PI}, {"g": "nuagesauvage", "p": V.call(-11, 66), "a": PI, "apprend": "nuagedodu"}, {"g": "cagevent", "id": "fa_vent_s", "p": V.call(-21, 67), "a": 0.0, "cond": ["fa_moulin_5", "fa_boite_s"], "fils": [Vector3(-27.6, 1.3, 55), Vector3(-53.2, 0.8, 67)]}, {"g": "perchoir", "p": V.call(-17, 69.6), "a": -0.6}, {"g": "ambre", "p": V.call(-29, 63.4)}, {"g": "ambre", "p": V.call(-50, 62)}, {"g": "oisillon", "id": "fa_oisillon_4", "p": V.call(-48.4, 70.6), "y": 0.5},
		{"g": "filet", "p": V.call(-58.4, 67), "h": 0.6, "t": V.call(12.2, 11.0), "haut": 15.4, "vis": 6.0, "faces": [0, 1, 2]}, {"g": "boitelettres", "id": "fa_boite_s", "p": V.call(-54.2, 67), "h": 0.55, "t": V.call(3.0, 4.0)}, {"g": "chardon", "p": V.call(-54.4, 67), "h": 0.6, "y": 2.6, "a": PI / 2}, {"g": "decor", "m": "pinpenche", "p": V.call(-58.4, 67), "a": 0.0, "r": 0.4}, {"g": "panneau", "p": V.call(-46, 63.2), "a": 0.5, "txt": ["Poste des falaises.", "Léger pour le voyage, lourd pour l'arrivée."]},
		{"g": "grandvent", "c": "#35c9c0", "cond": ["fa_vent_s"], "pts": [Vector3(-17, -3, 70), Vector3(-16.5, 2, 61.6), Vector3(-14, 4.5, 54), Vector3(-6, 4, 46), Vector3(4, 2, 36)]},
		# les Ebouriffes
		{"g": "camp", "id": "fa_camp", "m": "ebouriffe", "p": V.call(-32, 68), "n": 3, "r": 7.0}, {"g": "oeuf", "id": "fa_oeuf_camp", "don": "ambres", "p": V.call(-36.5, 70.2), "a": 0.2, "cond": ["fa_camp"]}, {"g": "panneau", "p": V.call(-37.6, 62.6), "a": 0.3, "txt": ["Les Ébouriffés. Ils grognent, ils éternuent, ils ont surtout besoin d'un bain.", "Et la mer de nuages, c'est juste là."]},
		# 10. le Balancier
		{"g": "moulinet", "id": "fa_bal_a", "p": V.call(36.4, 13), "y": 1.3, "a": PI / 2, "pied": true, "avec": "fa_bal_b"}, {"g": "moulinet", "id": "fa_bal_b", "p": V.call(34, 13), "y": 4.4, "a": PI, "pied": true, "avec": "fa_bal_a"}, {"g": "oeuf", "id": "fa_oeuf_balancier", "don": "ocre", "p": V.call(36.5, 5.8), "a": 0.4, "cond": ["fa_bal_a", "fa_bal_b"]}, {"g": "panneau", "p": V.call(43, 9.6), "a": 0.2, "txt": ["L'une rampe, l'autre grimpe.", "Elles ne tournent qu'ensemble."]}, {"g": "ambre", "p": V.call(44.8, 5.6)},
		# le Rond des Trois Vents, la Tresse et la Grande Vis
		{"g": "grandvent", "c": "#ffffff", "cond": ["fa_vent_m", "fa_vent_d", "fa_vent_s"], "pts": [Vector3(16, 1.8, 22), Vector3(24, 3, 18), Vector3(33, 4, 9), Vector3(39, 4, 4), Vector3(42, 2.5, -12)]}, {"g": "courant", "p": V.call(42, -20), "a": PI, "colonne": 2.4, "recul": 3.4, "haut": 14.5, "pen": 8.0, "c": "#ffb0c4", "cond": ["fa_vent_m", "fa_vent_d", "fa_vent_s"]}, {"g": "perchoir", "p": V.call(45.6, -13.4), "a": -0.6}, {"g": "panneau", "p": V.call(38.4, -13.8), "a": 0.5, "txt": ["Ici, les trois vents se donnaient la main.", "Ils montaient la dire bonjour au Vieux, tout en haut."]}, {"g": "chaussette", "p": V.call(47.0, -18.4), "a": 0.3, "s": 1.3},
		# le Grand Perchoir
		{"g": "decor", "m": "grandnid", "p": V.call(54, -50), "a": 0.0, "r": 0.0}, {"g": "passage", "id": "fa_porte_nid", "p": V.call(54, -50), "a": 0.0, "s": 1.1, "vers": "nid", "mains": 0, "cond": ["fa_vent_m", "fa_vent_d", "fa_vent_s"], "entrer": "Entrer sous l'aile du Vieux Ptéro", "sans": ["Trois nœuds sur la porte. Trois vents à trouver."]}, {"g": "voyage", "id": "fa_sommet", "p": V.call(48, -29), "a": 0.4}, {"g": "decor", "m": "murpattes", "p": V.call(61.4, -53.6), "a": 0.0, "r": 0.0}, {"g": "panneau", "p": V.call(65.6, -51.4), "a": -0.5, "txt": ["Le Mur des Premiers Sauts. Chaque petit y pose sa patte, juste avant.", "La plus haute est toute petite, et toute de travers."]}, {"g": "oisillon", "id": "fa_oisillon_5", "p": V.call(64, -30), "y": 0.5}, {"g": "ambre", "p": V.call(66, -46)},
		{"g": "vieux", "nom": "Auvent", "p": V.call(60.4, -43.6), "a": -0.3, "id": "fa_auvent", "cond": ["auvent"]},
		{"g": "grandvent", "c": "#ffe27a", "cond": ["auvent"], "boucle": true, "pts": [Vector3(12, 8, 28), Vector3(-20, 10, 24), Vector3(-55, 14.5, 22), Vector3(-66, 12, 40), Vector3(-56, 6, 57.5), Vector3(-30, 0, 68), Vector3(-6, 3, 69), Vector3(18, 9, 62), Vector3(43, 14, 60), Vector3(62, 13, 60), Vector3(69, 13, 34), Vector3(62, 14, 8), Vector3(56, 17, -16), Vector3(54, 17.3, -36), Vector3(36, 17, -52), Vector3(14, 13, -54), Vector3(-8, 13.5, -53), Vector3(-26, 11, -36), Vector3(-28, 9, -10), Vector3(-12, 8, 12)]},
	]}

const VENTS := ["fa_vent_m", "fa_vent_d", "fa_vent_s"]
static func prochain(m: Monde) -> Vector2: # ou la Girouette pointe son bec
	if Etat.fait("auvent"):
		for q in [["fa_boite_p", Vector2(68, 54)], ["fa_bal_a", Vector2(36, 13)], ["fa_course", Vector2(-49, 15.5)], ["fa_camp", Vector2(-32, 68)]]: if not Etat.fait(q[0]): return q[1]
		return Vector2(60, -44)
	if MecaFalaises.vents_libres() >= 3: return Vector2(33, 9)
	if not Etat.connus.has("eventail"): return Vector2(62, 43)
	for q in [["fa_vent_m", "fa_moulin_2", "fa_moulin_3", Vector2(-57, 22)], ["fa_vent_d", "fa_moulin_4", "fa_vasque", Vector2(17, -55)], ["fa_vent_s", "fa_moulin_5", "fa_boite_s", Vector2(-21, 67)]]: if not Etat.fait(q[0]) and Etat.fait(q[1]) and Etat.fait(q[2]): return q[3]
	if not Etat.fait("fa_vent_m"): return Vector2(-22, 28) if not Etat.fait("fa_moulin_2") else Vector2(-45, 26)
	if not Etat.connus.has("nuagedodu"): return Vector2(8, -15)
	if not Etat.fait("fa_vent_d"): return Vector2(12, -44) if not Etat.fait("fa_moulin_4") else Vector2(-8, -53)
	if not Etat.connus.has("oeufballon"): return Vector2(-12, 47)
	return Vector2(-20, 55) if not Etat.fait("fa_moulin_5") else Vector2(-54, 67)
static func objectif(m: Monde) -> String:
	var n := MecaFalaises.vents_libres(); var p: Vector3 = m.heros.global_position
	if Etat.fait("auvent"): return "Le vent est revenu. Il reste des trésors à trouver !" if Etat.fait("vu_archipel") else "Le vent est revenu ! Dans la Vallée, une porte sent le sel, au sud-ouest"
	if not Etat.connus.has("eventail"): return "Touche l'Éventine du Balcon, celle qui souffle"
	if not Etat.fait("fa_porte_1") and p.x > 45.0 and p.z > 36.0: return "Fais tourner la roue de plumes, près du Portail"
	if not Etat.fait("fa_vu_vertige") and n < 3: return "Parle à Tonton Vertige, à Nid-sur-Nid"
	if n >= 3: return "Entre dans le nid géant" if p.x > 36.0 and p.z < -22.0 and p.y > 10.0 else "Suis la tresse des vents, au nord-est du village, avec des plumes"
	if not Etat.connus.has("nuagedodu") and Etat.fait("fa_vent_m"): return "Monte sur le nuage qui bâille, au nord du village"
	if not Etat.connus.has("oeufballon") and Etat.fait("fa_vent_d"): return "Touche l'œuf à pois, au sud-ouest du village"
	return "Dénoue les trois Grands Vents (%d sur 3)" % n

static func gardien_soigne(_m: Monde) -> void: pass
static func parler(_m: Monde, x: Mecanisme) -> Array:
	var l: Array = []; var n := MecaFalaises.vents_libres(); var fin: bool = Etat.fait("auvent")
	match x.id:
		"fa_vertige":
			if Etat.ambres >= 20 and not Etat.fait("fa_troc") and (Etat.fait("fa_vu_vertige") or n >= 3): Etat.ambres -= 20; Etat.ocre_max += 1; Etat.faire("fa_troc"); Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["Vingt perles ! Bien lourdes ! Avec ça dans les poches, je ne m'envolerai jamais.", "Tiens, un pot d'ocre."]
			elif fin: l = ["J'ai regardé en bas. C'est rose.", "Soixante ans, et personne ne m'avait dit que c'était rose."]
			elif not Etat.fait("fa_vu_vertige") and n < 3: Etat.faire("fa_vu_vertige"); l = ["Ne bouge plus ! Tu es à douze pas du bord. Moi, à treize. J'ai compté.", "Le Blanc a noué nos trois Grands Vents. Un à l'ouest, en haut des Marches. Un au nord, sur la Tour. Un au sud, tout en bas, brr.", "Et là-haut, le Vieux ne vole plus. Il nous rattrapait tous, avant."]
			elif n >= 3: l = ["Les trois vents ! Ils font une tresse, là, vers le nord-est.", "Prends tes plumes et suis-la. Moi, je tiens le piquet."]
			elif n == 2: l = ["Encore un nœud. J'ai desserré une corde. Une petite.", "Ne le dis à personne."]
			else: l = [["Je vis ici depuis soixante ans. Je n'ai jamais regardé en bas.", "Il paraît que c'est joli."], ["C'est moi qui ai mis les filets. Ça arrête les gens.", "Ça n'arrête pas le chagrin, j'ai essayé."]][int(x.t) % 2]
			if not Etat.fait("fa_troc") and Etat.ambres < 20: l.append("Et si tu trouves vingt perles d'ambre, j'ai un pot d'ocre pour toi.")
		"fa_ficelle":
			if fin: l = ["Trente-deux cerfs-volants en l'air ! Il m'en manque un.", "C'est moi. Je vais me coudre des ailes."]
			else:
				if not Etat.fait("fa_vu_ficelle"): Etat.faire("fa_vu_ficelle"); l = ["Un cerf-volant sans vent, tu sais ce que c'est ? Une chaussette. Je fabrique des chaussettes. Je suis très malheureuse.", "J'en ai laissé quatre dehors, au bout de leur bâton. Si tu as un peu de souffle…"]
				l.append("Le vent, c'est simple. Il emporte le léger. Devant du lourd, il grimpe. Moi, devant du lourd, je râle.")
				if not Etat.fait("fa_vent_m"): l.append("À l'ouest, la roue est trop haute ? Mets un caillou dans les pattes du vent.")
				elif not Etat.fait("fa_vent_d"): l.append("Au nord, ce qui a des doigts reste collé. Ton feu, il a des doigts ?")
				elif not Etat.fait("fa_vent_s"): l.append("Au sud, c'est trop lourd ? Rends-le léger. Envoie-le. Le chardon fera le reste.")
				elif not Etat.fait("fa_boite_p"): l.append("La pierre qui danse, au Balcon ? Elle ne s'arrêtera pas toute seule. Il faudrait lui enlever son vent.")
				if n < 3: l.append("Et si tu ne sais plus où aller, regarde les cordes des cages. La corde grise te dit où.")
		"fa_ploum":
			var c := MecaFalaises.oisillons()
			if c >= 5 and not Etat.fait("fa_merci_ploum"): Etat.faire("fa_merci_ploum"); Etat.vie_max += 1; Etat.vie = Etat.vie_max; Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["Ils sont tous là !", "Tiens, c'est mon courage. Prends-le, moi je n'en ai pas encore besoin."]
			elif fin: l = ["J'AI SAUTÉ ! J'ai crié tout le long ! Il était dessous !", "Je recommence. Demain. Non, maintenant."]
			elif not Etat.fait("fa_vu_ploum"): Etat.faire("fa_vu_ploum"); l = ["Je vais sauter. Demain.", "Avant, on sautait tous. Et lui, il était toujours dessous. Toujours. Une fois, j'ai fait exprès de tomber mal : il était là aussi."]
			else: l = [["Je vais sauter. Demain.", "Hier aussi, j'avais dit demain."], ["Bout-de-Plume ? Moi, je crois qu'il est juste parti loin."]][int(x.t) % 2]
			if c < 5: l.append("Les oisillons ont peur, maintenant. Il leur faut juste un peu de vent sous le ventre. (%d sur 5)" % c)
		"fa_virgule":
			if not Etat.connus.has("ptero"): Etat.apprendre("ptero"); _m.hud.carte_empreinte("ptero"); _m.jeu.garder(); l = ["Cui.", "(Elle te prête la forme de ses ailes. Ta main s'en souviendra.)"]
			elif fin: l = ["Cui ! Cui !", "(Ploum traduit : « Le soir, il rentre dormir sur son plateau, dans ta vallée. Il a un appartement, maintenant. »)"]
			elif not Etat.fait("fa_vu_virgule"): Etat.faire("fa_vu_virgule"); l = ["Cui.", "(Ploum traduit : « C'est Virgule. Son frère, c'est Bout-de-Plume. On ne l'a pas revu. Virgule, elle, dit qu'il est en retard. »)"]
			else: l = ["Cui ?", "(Ploum traduit : « Elle dit que ta peinture a la mèche de quelqu'un. »)"]
		"fa_auvent": l = [["Le ruban doré passe juste au-dessus d'ici. C'est la Grande Ronde.", "Prends tes plumes et saute dedans, au milieu du Perchoir."], ["Mille et un printemps. Mille et un petits.", "Le compte est bon."], ["Tu veux sauter encore ? Vas-y.", "Je suis dessous."], ["Il ne tenait pas sur mon dos.", "C'est qu'il n'en avait plus besoin."]][int(x.t) % 4]
	return l
