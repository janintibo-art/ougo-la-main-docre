extends Node
# Fabrique les reliefs et les cartes : godot --headless res://tools/cuire.tscn -- [noms]
func _ready() -> void:
	var choix := OS.get_cmdline_user_args(); var carte := {"coeur": ["#a8e0a8", "#ffd8e4", "#ffe6a8", "#ffd0b0", "#ffffff", "#ece8f6", "#ff9a7a", "#f4f0f6"], "plateau": ["#a8d078", "#c8d878", "#f0cfa8", "#e0c4a8", "#8fd0f0", "#5a5ac0", "#8a72b4", "#ece0f0"], "archipel": ["#8fdc8a", "#c8e88a", "#fff0cf", "#ffe6b8", "#5fe3d6", "#2f9fd8", "#e0705f", "#e6f0f2"], "falaises": ["#a8e6c0", "#8fdcc8", "#ffe9cf", "#ffd9c4", "#ffdfe8", "#f6b8d0", "#c23f66", "#fbeaf0"], "desert": ["#ffd27a", "#f0a25a", "#fff0cf", "#ffe4a0", "#5fe0d0", "#2f9fb8", "#a5506a", "#f6ecdf"], "vallee": ["#ffc46b", "#ff9a6a", "#fff0cf", "#ffe9b8", "#3fc9c9", "#2597b8", "#a5506a", "#efe8f2"], "foret": ["#a5e06a", "#ffd766", "#f6d2a0", "#e8d49a", "#4fd6b8", "#2a9aa8", "#8a3f48", "#eef0dc"], "marais": ["#5fcf9a", "#9a86e0", "#f0d9a8", "#9fd8b0", "#3fc4c4", "#1f6fa0", "#4a3a80", "#c9d4e6"], "toundra": ["#c9dcff", "#eef3ff", "#d9b8e8", "#c2d0f5", "#3f8fe0", "#2a5cc0", "#5a4fa8", "#e6e4f4", "#8fe4ff"], "volcan": ["#ffa08a", "#c98ad0", "#ffe6c8", "#ffc9a0", "#ff7a4a", "#e8416a", "#5a3f70", "#f4e2ea"]}   # pre, hauteur, chemin, sable, eau, fond, falaise, blanc, glace
	for n in ["vallee", "grotte", "marais", "ventre", "foret", "arbre", "toundra", "glacier", "volcan", "panier", "desert", "crane", "falaises", "nid", "archipel", "nacre", "plateau", "tonnerre", "coeur", "blanche", "glissade"] if choix.is_empty() else choix:
		var t := Time.get_ticks_msec(); var d: Dictionary = load("res://scripts/regions/%s.gd" % n).donnees(); var c := Terrain.generer(d); preload("res://tools/loin.gd").ajouter(c); ResourceSaver.save(c, "res://mondes/%s.res" % n, ResourceSaver.FLAG_COMPRESS)
		if carte.has(n):
			var k: Array = carte[n]; var fond: float = {"vallee": -1.6, "foret": -4.6}.get(n, -2.2)
			var im := Image.create(640, 640, false, Image.FORMAT_RGB8)
			for j in 640:
				for i in 640:
					var x := (i / 640.0 - 0.5) * 160; var z := (j / 640.0 - 0.5) * 160; var h := c.hauteur(x, z); var m := c.teinte(x, z); var co := Color(k[0]).lerp(Color(k[1]), clampf(h / 6.0, 0, 1))
					if m.r > 0.5: co = Color(k[2])
					if m.g > 0.5: co = Color(k[3])
					if m.a < 0.5: co = Color(k[8])
					if h < d.eau: co = (Color(k[4]) if h > fond else Color(k[5])).lerp(Color(k[2]), 0.35 if m.r > 0.5 else 0.0)
					if c.pente(x, z) > 1.1 and h > -0.3: co = Color(k[6])
					if maxf(absf(x), absf(z)) > 73.5: co = Color(k[7])
					im.set_pixel(i, j, co)
			im.save_png("res://images/carte_%s.png" % n)
		print("CUIT ", n, " ", Time.get_ticks_msec() - t, " ms")
	get_tree().quit()
