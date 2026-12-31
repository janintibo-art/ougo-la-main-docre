extends Node
# Mesure dans un vrai casque (outils/casque.sh) : au village puis en foret, on enleve une chose a la fois et on note le temps de la carte graphique et du processeur.
# Resultats : lignes MESURE du journal, et user://mesures.txt
var j: Jeu; var v: Vr; var x: Object; var ecr: Viewport; var L: Array[String] = []; var env: Environment; var mats: Array = []; var passes := {}; var seuls := Array(OS.get_environment("SEULS").split(",", false))
func dire(s: String) -> void: print("MESURE ", s); L.append(s)
func _materiaux() -> void:
	mats.clear(); passes.clear()
	for n in j.find_children("*", "GeometryInstance3D", true, false):
		for m in [n.material_override, n.material_overlay]: if m is ShaderMaterial and m not in mats: mats.append(m); passes[m] = m.next_pass
func _sols() -> Array: return j.monde.find_children("*", "MeshInstance3D", true, false).filter(func(n: MeshInstance3D) -> bool: return n.material_override is ShaderMaterial and n.material_override.shader.resource_path.ends_with("terrain.gdshader") or (n.mesh and n.mesh.get_surface_count() > 0 and n.mesh.surface_get_material(0) is ShaderMaterial and n.mesh.surface_get_material(0).shader.resource_path.ends_with("terrain.gdshader")))
func _herbes() -> Array: return j.monde.find_children("*", "MultiMeshInstance3D", true, false)
func _fov(n: int) -> void: if x: x.foveation_dynamic = false; x.foveation_level = n
func regler(c: String, oui: bool) -> void:
	match c:
		"bords 3": _fov(3 if oui else 1)
		"bords 2": _fov(2 if oui else 1)
		"lissage 2x": ecr.msaa_3d = Viewport.MSAA_2X if oui else Viewport.MSAA_4X
		"sans ombres": j.monde.soleil.shadow_enabled = not oui
		"sans panneau": v.ecran.visible = not oui; j.hud.set_process(not oui)
		"panneau 8 points": v.ecran.material_override.set_shader_parameter("points", 8 if oui else 4)
		"sans reglage de couleur": env.adjustment_enabled = not oui
		"sans contours": for m in mats: m.next_pass = null if oui else passes[m]
		"sans sol": for n in _sols(): n.visible = not oui
		"sans herbes ni feuillages": for n in _herbes(): n.visible = not oui
		"panneau fige": j.hud.set_process(not oui)
		"sans monde": j.monde.visible = not oui
		"jeu arrete": j.process_mode = Node.PROCESS_MODE_DISABLED if oui else Node.PROCESS_MODE_INHERIT
		"image 1.2": if x: x.render_target_size_multiplier = 1.2 if oui else 1.0
		"allege": for k in ["bords 2", "lissage 2x", "sans reglage de couleur"]: regler(k, oui)
func _ready() -> void:
	Etat.fichier = "user://mesure_partie.json"; AudioServer.set_bus_mute(0, true); process_mode = PROCESS_MODE_ALWAYS
	j = load("res://jeu.tscn").instantiate(); add_child(j); v = j.vr; ecr = get_viewport(); x = XRServer.find_interface("OpenXR") if v and v.reel else null
	if x: x.render_target_size_multiplier = 1.0; if x.has_method("set_gpu_level"): x.set_gpu_level(2); x.set_cpu_level(2)
	for q in Empreintes.TOUT: Etat.apprendre(q)
	RenderingServer.viewport_set_measure_render_time(ecr.get_viewport_rid(), true); RenderingServer.viewport_set_measure_render_time(v.vue.get_viewport_rid(), true)
	for i in 90: await get_tree().process_frame
	dire("casque %s, image %s, finesse %d" % [OS.get_model_name(), x.get_render_target_size() if x else ecr.get_visible_rect().size, Etat.finesse])
	for lieu in [["vallee", Vector3(1.5, 0, 21), 0.25], ["foret", Vector3(-19, 7.6, 11), 0.5]]:
		j.charger(lieu[0], lieu[1]); j.joue = true; j.hud.ecran = ""; j.hud.lignes = []; j.heros.bloque = true; v.cap = lieu[2]; v.recentrer(); env = j.monde.env
		await attendre(3.0); _materiaux(); _fov(1); dire("--- %s : %d matieres, %d sols, %d groupes d'herbes" % [lieu[0], mats.size(), _sols().size(), _herbes().size()])
		for c in ["tel quel", "bords 2", "bords 3", "lissage 2x", "sans ombres", "sans panneau", "panneau fige", "panneau 8 points", "sans reglage de couleur", "sans contours", "sans sol", "sans herbes ni feuillages", "sans monde", "jeu arrete", "allege", "tel quel"]:
			if seuls.is_empty() or c in seuls: await mesurer(c)
	await mesurer("image 1.2")
	var f := FileAccess.open("user://mesures.txt", FileAccess.WRITE); f.store_string("\n".join(L)); f.close(); print("MESURE FINIE"); get_tree().quit()
func attendre(s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < s * 1000.0: await get_tree().process_frame
func mesurer(c: String) -> void:
	regler(c, true); await attendre(1.0); print("MESURE debut ", c); var r := ecr.get_viewport_rid(); var h := v.vue.get_viewport_rid(); var n := 0; var g := 0.0; var gh := 0.0; var p := 0.0; var t0 := Time.get_ticks_usec(); var pr := 0.0; var ph := 0.0; var tp := 0.0
	while Time.get_ticks_usec() - t0 < 2000000:
		await get_tree().process_frame; n += 1; g += RenderingServer.viewport_get_measured_render_time_gpu(r); gh += RenderingServer.viewport_get_measured_render_time_gpu(h); p += RenderingServer.viewport_get_measured_render_time_cpu(r) + RenderingServer.viewport_get_measured_render_time_cpu(h) + RenderingServer.get_frame_setup_time_cpu()
	pr = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0; ph = Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0; var s := (Time.get_ticks_usec() - t0) / 1000000.0
	dire("%-26s %5.1f images/s, carte %5.2f ms + panneau %5.2f, dessin %5.2f ms, scripts %5.2f (pire), physique %5.2f (pire), %d appels, %d k triangles" % [c, n / s, g / n, gh / n, p / n, pr, ph, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	regler(c, false)
