extends Node
# Memoire de la carte graphique, cout des recherches d'Ougo, et memoire apres plusieurs tours des vingt cartes
func _ready() -> void:
	Etat.fichier = "user://essai.json"; AudioServer.set_bus_mute(0, true); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var j: Jeu = load("res://jeu.tscn").instantiate(); add_child(j); for i in 90: await get_tree().process_frame
	var mo := func(q: int) -> float: return RenderingServer.get_rendering_info(q) / 1048576.0
	print("MESURE titre : video %.0f Mo, textures %.0f Mo, vues %d" % [mo.call(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED), mo.call(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED), j.hud.get_children().filter(func(q: Node) -> bool: return q is SubViewport).size()])
	Etat.neuf(); for id in Empreintes.TOUT: Etat.apprendre(id)
	j.hud.ecran = ""; j.joue = true
	for v in [["vallee", Vector3(1.5, 0, 21)], ["foret", Vector3(-13, 0, 14.5)], ["archipel", Vector3(-6, 0, -25)], ["falaises", Vector3(12, 0, 30)], ["coeur", Vector3(0, 0.2, 51)]]:
		j.charger(v[0], v[1]); var h: Heros = j.heros; h.bloque = false; h.corps.rotation.y = PI; for i in 40: await get_tree().physics_frame
		var l := []
		for f in ["_proche", "_cherche_liane", "_travee"]:
			var t0 := Time.get_ticks_usec(); var arg: Array = [h.devant()] if f == "_travee" else []; for i in 500: h.callv(f, arg)
			l.append("%s %.0f us" % [f, (Time.get_ticks_usec() - t0) / 500.0])
		print("MESURE ", v[0], " : ", ", ".join(l), ", physique entiere %.2f ms, image %.2f ms" % [Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PROCESS) * 1000])
	for tour in 4:
		var pire := 0; var nom := ""
		for n in Hud.TERRES:
			var t0 := Time.get_ticks_msec(); j.charger(n); var d := Time.get_ticks_msec() - t0; if d > pire: pire = d; nom = n
			for i in 4: await get_tree().physics_frame
		for i in 60: await get_tree().process_frame
		print("MESURE tour %d (%d cartes) : memoire %.0f Mo, video %.0f Mo, objets %d, noeuds %d, orphelins %d, chargement le plus long %d ms (%s)" % [tour + 1, Hud.TERRES.size(), OS.get_static_memory_usage() / 1048576.0, mo.call(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED), Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), pire, nom])
	get_tree().quit()
