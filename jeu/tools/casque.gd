extends Node
const TAILLES := [0.85, 1.0, 1.2, 1.35]
const LIEUX := [["vallee", Vector3(1.5, 0, 21), 0.25], ["foret", Vector3(-19, 7.6, 11), -0.9], ["foret", Vector3(-12, 0, 15), 0.5], ["plateau", Vector3(6, 0.2, 40), 0.1], ["toundra", Vector3(1.5, 0, 25), 0.3], ["falaises", Vector3(12, 0, 34), 0.2], ["desert", Vector3(1, 0, 9), 0.2]]
const AILLEURS := [["foret", Vector3(-28, 16.7, -50), -0.6], ["marais", Vector3(22, 0, 12), 0.3], ["plateau", Vector3(6, 0.2, 40), 0.1], ["toundra", Vector3(1.5, 0, 25), 0.3], ["volcan", Vector3(1, 0, -12), 0.3], ["falaises", Vector3(12, 0, 34), 0.2], ["desert", Vector3(1, 0, 9), 0.2], ["archipel", Vector3(0, 1, -66), 3.2], ["coeur", Vector3(0, 0.2, 10), 0.0]]
# Mesure dans un vrai casque (outils/casque.sh) : au village puis en foret, on enleve une chose a la fois et on note le temps de la carte graphique et du processeur.
# Resultats : lignes MESURE du journal, et user://mesures.txt
var j: Jeu; var v: Vr; var x: Object; var ecr: Viewport; var L: Array[String] = []; var env: Environment; var mats: Array = []; var passes := {}; var seuls := Array(OS.get_environment("SEULS").split(",", false))
func dire(s: String) -> void: print("MESURE ", s); L.append(s)
func _materiaux() -> void:
	mats.clear(); passes.clear()
	for n in j.find_children("*", "GeometryInstance3D", true, false):
		for m in [n.material_override, n.material_overlay, n.get_meta("plein") if n.has_meta("plein") else null, n.get_meta("ouvre") if n.has_meta("ouvre") else null]: if m is ShaderMaterial and m not in mats: mats.append(m); passes[m] = m.next_pass
func _sols() -> Array: return j.monde.find_children("*", "MeshInstance3D", true, false).filter(func(n: MeshInstance3D) -> bool: return n.material_override is ShaderMaterial and n.material_override.shader.resource_path.ends_with("terrain.gdshader") or (n.mesh and n.mesh.get_surface_count() > 0 and n.mesh.surface_get_material(0) is ShaderMaterial and n.mesh.surface_get_material(0).shader.resource_path.ends_with("terrain.gdshader")))
func _herbes() -> Array: return j.monde.find_children("*", "MultiMeshInstance3D", true, false).filter(func(n: Node) -> bool: return n.has_meta("plante"))
func _plantes(f: Callable, oui: bool) -> void: for n in _herbes(): if f.call(n.get_meta("plante")): n.visible = oui
var nus := {}; var brut: Texture2D
func _nu(m: ShaderMaterial) -> ShaderMaterial:
	if not nus.has(m): nus[m] = m.duplicate(); nus[m].next_pass = null
	return nus[m]
func _fov(n: int) -> void: if x: x.foveation_dynamic = false; x.foveation_level = n
func regler(c: String, oui: bool) -> void:
	if c.begins_with("image 1") and c.ends_with("x"): # taille de l'image et lissage
		if x: x.render_target_size_multiplier = float(c.substr(6, 4)) if oui else 1.0
		ecr.msaa_3d = Viewport.MSAA_2X if c.ends_with("2x") and oui else Viewport.MSAA_4X; return
	if c == "texture brute":
		if oui: var im: Image = load("res://images/traits.png").get_image(); im.clear_mipmaps(); brut = ImageTexture.create_from_image(im)
		for m in mats: if m.get_shader_parameter("traits"): m.set_shader_parameter("traits", brut if oui else load("res://images/traits.png"))
		return
	match c:
		"bords 1": _fov(1 if oui else 0)
		"bords 3": _fov(3 if oui else 0)
		"bords 2": _fov(2 if oui else 0)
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
		"allege": for k in ["lissage 2x", "contours pres"]: regler(k, oui)
		"effacement partout": j.monde.set_process(not oui); for g in get_tree().get_nodes_in_group("ouvrables"): if oui: g.material_override = g.get_meta("ouvre")
		"moyennes 45 m": for n in _herbes(): if n.visibility_range_end > 70.0: n.visibility_range_end = 45.0 if oui else 80.0
		"moyennes sans contour":
			for n in _herbes():
				if n.get_meta("plante") in Monde.FEUILLUS or n.material_override == null: continue
				if oui and n.material_override.next_pass: n.set_meta("avant", n.material_override); n.material_override = _nu(n.material_override)
				elif not oui and n.has_meta("avant"): n.material_override = n.get_meta("avant"); n.remove_meta("avant")
		"allege 2": for k in ["lissage 2x", "moyennes 45 m", "contours pres"]: regler(k, oui)
		"image 0.9": ecr.scaling_3d_scale = 0.9 if oui else 1.0
		"sans arbres": _plantes(func(n: String) -> bool: return n in Monde.FEUILLUS, not oui)
		"sans petites herbes": _plantes(func(n: String) -> bool: return n in Monde.PETITS, not oui)
		"sans plantes moyennes": _plantes(func(n: String) -> bool: return n not in Monde.PETITS and n not in Monde.FEUILLUS, not oui)
		"contours pres": # au-dela de 25 m, les plantes qui ne sont pas des arbres perdent leur trait d'encre
			for g in _herbes():
				if g.get_meta("plante") in Monde.FEUILLUS: continue
				if oui and g.material_override.next_pass and (g.global_transform * g.get_aabb()).grow(25.0).has_point(j.heros.global_position) == false: g.set_meta("avant", g.material_override); g.material_override = _nu(g.material_override)
				elif not oui and g.has_meta("avant"): g.material_override = g.get_meta("avant"); g.remove_meta("avant")
func _ready() -> void:
	Etat.fichier = "user://mesure_partie.json"; AudioServer.set_bus_mute(0, true); process_mode = PROCESS_MODE_ALWAYS
	j = load("res://jeu.tscn").instantiate(); add_child(j); v = j.vr; ecr = get_viewport(); x = XRServer.find_interface("OpenXR") if v and v.reel else null
	if x: x.render_target_size_multiplier = 1.0; if x.has_method("set_gpu_level"): x.set_gpu_level(2); x.set_cpu_level(2)
	for q in Empreintes.TOUT: Etat.apprendre(q)
	RenderingServer.viewport_set_measure_render_time(ecr.get_viewport_rid(), true); RenderingServer.viewport_set_measure_render_time(v.vue.get_viewport_rid(), true)
	for i in 90: await get_tree().process_frame
	if OS.get_environment("DETAIL") != "": await detail(); get_tree().quit(); return
	dire("casque %s, image %s, finesse %d" % [OS.get_model_name(), x.get_render_target_size() if x else ecr.get_visible_rect().size, Etat.finesse])
	# La taille de l'image ne redescend pas bien en cours de route : on fait donc le tour des lieux une taille apres l'autre, de la plus petite a la plus grande
	for t in TAILLES:
		if x: x.render_target_size_multiplier = t
		for lieu in LIEUX:
			j.charger(lieu[0], lieu[1]); j.joue = true; j.hud.ecran = ""; j.hud.lignes = []; j.heros.bloque = true; v.cap = lieu[2]; v.recentrer(); env = j.monde.env
			await attendre(1.5); _materiaux(); _fov(0); ecr.msaa_3d = Viewport.MSAA_2X if lieu[0] == "foret" else Viewport.MSAA_4X
			await mesurer("%s %.2f %s" % [lieu[0], t, x.get_render_target_size() if x else ecr.get_visible_rect().size])
	# a l'oeil : trois images numerotees, au village. Celui qui porte le casque dit laquelle est la plus nette
	var fil: Object = Engine.get_singleton("OpenXRFbCompositionLayerSettingsExtension") if Engine.has_singleton("OpenXRFbCompositionLayerSettingsExtension") else null
	var e := Label.new(); e.position = Vector2(500, 300); e.add_theme_font_size_override("font_size", 90); e.add_theme_color_override("font_outline_color", Color.BLACK); e.add_theme_constant_override("outline_size", 20); v.vue.add_child(e)
	j.charger("vallee", Vector3(1.5, 0, 21)); j.joue = true; j.hud.ecran = ""; j.hud.lignes = []; j.heros.bloque = true; v.cap = 0.25; v.recentrer(); ecr.msaa_3d = Viewport.MSAA_4X
	for q in [[1, 1.0, 0], [2, 1.2, 0], [3, 1.2, 2]]:
		if x: x.render_target_size_multiplier = q[1]
		if fil: fil.set("projection_layer_sharpening_mode", q[2])
		e.text = "IMAGE %d" % q[0]; await mesurer("oeil %d, taille %.2f, accentuation %d" % q); await attendre(9.0)
	var f := FileAccess.open("user://mesures.txt", FileAccess.WRITE); f.store_string("\n".join(L)); f.close(); print("MESURE FINIE"); get_tree().quit()
func detail() -> void: # sur le PC : ce que chaque modele ajoute, en triangles, dans la vue la plus lourde (DETAIL=1)
	j.charger("foret", Vector3(-19, 7.6, 11)); j.joue = true; j.hud.ecran = ""; j.heros.bloque = true; v.cap = float(OS.get_environment("DETAIL")); v.recentrer(); await attendre(2.0)
	var t := {}
	for g in j.monde.find_children("*", "GeometryInstance3D", true, false):
		var n := ""; var q: Node = g
		while q and q != j.monde and n == "": n = q.get_meta("plante") if q.has_meta("plante") else q.scene_file_path.get_file(); q = q.get_parent()
		if n == "": n = "sol et divers"
		if not t.has(n): t[n] = []
		if g.visible: t[n].append(g)
	var c := func() -> int: return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	get_tree().paused = true; var r := []; for i in 6: await get_tree().process_frame
	var tot: int = c.call(); var om := OS.get_environment("OMBRES") != ""   # OMBRES=1 : seulement ce que pesent les ombres
	for n in t:
		var av := {}
		for g in t[n]:
			if om: av[g] = g.cast_shadow; if g.cast_shadow == 3: g.visible = false
			if om: g.cast_shadow = 0
			else: g.visible = false
		for i in 4: await get_tree().process_frame
		r.append([tot - c.call(), n, t[n].size()])
		for g in t[n]:
			if om: g.cast_shadow = av[g]
			g.visible = true
		for i in 3: await get_tree().process_frame
	r.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0]); print("MESURE total ", tot / 1000, " k triangles")
	for x in r.slice(0, 22): print("MESURE %-24s %4d k triangles, %d pieces" % [x[1], x[0] / 1000, x[2]])
func attendre(s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < s * 1000.0: await get_tree().process_frame
func mesurer(c: String) -> void:
	regler(c, true); await attendre(0.7); print("MESURE debut ", c); var r := ecr.get_viewport_rid(); var h := v.vue.get_viewport_rid(); var n := 0; var g := 0.0; var gh := 0.0; var p := 0.0; var t0 := Time.get_ticks_usec(); var pr := 0.0; var ph := 0.0; var tp := 0.0
	while Time.get_ticks_usec() - t0 < 3000000:
		await get_tree().process_frame; n += 1; g += RenderingServer.viewport_get_measured_render_time_gpu(r); gh += RenderingServer.viewport_get_measured_render_time_gpu(h); p += RenderingServer.viewport_get_measured_render_time_cpu(r) + RenderingServer.viewport_get_measured_render_time_cpu(h) + RenderingServer.get_frame_setup_time_cpu()
	pr = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0; ph = Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0; var s := (Time.get_ticks_usec() - t0) / 1000000.0
	dire("%-34s %5.1f images/s, carte %5.2f ms + panneau %5.2f, dessin %5.2f ms, scripts %5.2f (pire), physique %5.2f (pire), %d appels, %d k triangles" % [c, n / s, g / n, gh / n, p / n, pr, ph, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	regler(c, false)
