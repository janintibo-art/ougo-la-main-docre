extends SceneTree
# Fabrique les reliefs et la carte : godot --headless -s tools/cuire.gd
func _init() -> void:
	for n in ["vallee", "grotte"]:
		var t := Time.get_ticks_msec(); var d: Dictionary = load("res://scripts/regions/%s.gd" % n).donnees(); var c := Terrain.generer(d); ResourceSaver.save(c, "res://mondes/%s.res" % n, ResourceSaver.FLAG_COMPRESS)
		if n == "vallee":
			var im := Image.create(640, 640, false, Image.FORMAT_RGB8)
			for j in 640:
				for i in 640:
					var x := (i / 640.0 - 0.5) * 160; var z := (j / 640.0 - 0.5) * 160; var h := c.hauteur(x, z); var m := c.teinte(x, z); var co := Color("#ffc46b").lerp(Color("#ff9a6a"), clampf(h / 6.0, 0, 1))
					if m.r > 0.5: co = Color("#fff0cf")
					if m.g > 0.5: co = Color("#ffe9b8")
					if h < d.eau: co = Color("#3fc9c9") if h > -1.6 else Color("#2597b8")
					if c.pente(x, z) > 1.1 and h > -0.3: co = Color("#a5506a")
					if maxf(absf(x), absf(z)) > 73.5: co = Color("#efe8f2")
					im.set_pixel(i, j, co)
			im.save_png("res://images/carte_vallee.png")
		print("CUIT ", n, " ", Time.get_ticks_msec() - t, " ms")
	quit()
