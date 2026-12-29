extends Node
# Mesure le temps de la carte graphique a la taille d'un casque (deux yeux cote a cote)
func _ready() -> void:
	Etat.fichier = "user://essai.json"; AudioServer.set_bus_mute(0, true); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var j: Jeu = load("res://jeu.tscn").instantiate(); add_child(j); j.hud.ecran = ""; j.joue = true
	var sv := SubViewport.new(); sv.size = Vector2i(4128, 2208); sv.msaa_3d = Viewport.MSAA_4X; sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; sv.world_3d = get_viewport().world_3d; sv.mesh_lod_threshold = get_viewport().mesh_lod_threshold; add_child(sv); var c := Camera3D.new(); c.fov = 95; c.far = 500; sv.add_child(c); get_viewport().disable_3d = true
	var r := sv.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(r, true)
	for v in [["falaises", Vector3(12, 0, 34), 0.2], ["falaises", Vector3(-55, 10, 26), 1.6], ["falaises", Vector3(54, 13.5, -40), 0.3], ["nid", Vector3(18, 5, -43), -1.3], ["vallee", Vector3(1.5, 0, 21), 0.3], ["vallee", Vector3(-2, 0, -4), 0.5], ["vallee", Vector3(26, 0, -45), 0.2], ["grotte", Vector3(0, 0, -34), 0.0], ["marais", Vector3(22, 0, 12), 0.3], ["marais", Vector3(50, 0, 8), 1.3], ["marais", Vector3(9, 0, -34), 0.0], ["ventre", Vector3(37, 0, 14), 0.2], ["foret", Vector3(-12, 0, 15), 0.5], ["foret", Vector3(-19, 7.6, 11), -0.9], ["foret", Vector3(34, 0, -26), 0.2], ["foret", Vector3(-28, 16.7, -50), -0.6], ["arbre", Vector3(34, 0, 12), 0.2], ["toundra", Vector3(1.5, 0, 25), 0.3], ["toundra", Vector3(-36, 0, 14), 1.4], ["toundra", Vector3(56, 17.6, -57), 3.1], ["toundra", Vector3(-11, 0, -14), 2.6], ["toundra", Vector3(14, 0, -52), 0.0], ["glacier", Vector3(3, 0, 26), 0.0], ["glacier", Vector3(4, 0, -34), 1.5], ["volcan", Vector3(1, 0, -12), 0.3], ["volcan", Vector3(-26, 0, -20), 1.57], ["volcan", Vector3(52, 0, 0), -0.9], ["volcan", Vector3(1, 0, 48), 3.3], ["panier", Vector3(0, 0, 26), 0.0], ["panier", Vector3(-9, 0, -44), -0.7], ["desert", Vector3(1, 0, 9), 0.2], ["desert", Vector3(56, 13.6, 50), 1.9], ["desert", Vector3(-65, 0, 0.5), -1.57], ["desert", Vector3(22, 0, 34), 3.14], ["crane", Vector3(0, 0, 30), 0.0], ["crane", Vector3(1.5, 0, -40), -1.57]]:
		if not OS.get_cmdline_user_args().is_empty() and v[0] not in OS.get_cmdline_user_args(): continue   # banc.sh volcan : cette terre seulement
		j.charger(v[0], v[1]); c.position = j.heros.position + Vector3(sin(v[2]) * 5.6, 4.4, cos(v[2]) * 5.6); c.look_at(j.heros.position)
		for i in 60: await get_tree().process_frame
		var g := 0.0; var p := 0.0; var f := 0.0
		for i in 60: await get_tree().process_frame; g += RenderingServer.viewport_get_measured_render_time_gpu(r); p += RenderingServer.viewport_get_measured_render_time_cpu(r); f += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
		var inf := func(a: int, b: int) -> int: return RenderingServer.viewport_get_render_info(r, a, b)
		print("BANC %-8s %-20s carte %.1f ms, processeur %.1f ms, physique %.1f ms, vue %4d k triangles %3d appels, ombres %4d k triangles %3d appels" % [v[0], v[1], g / 60, p / 60, f / 60 * 1000, inf.call(0, 1) / 1000, inf.call(0, 2), inf.call(1, 1) / 1000, inf.call(1, 2)])
	get_tree().quit()
