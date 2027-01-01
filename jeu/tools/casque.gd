extends Node
const CHOSES := ["tel quel", "sans lampes", "plantes sans lampes", "3 lampes", "2 lampes", "encre des arbres a 35 m", "ombres a 16 m", "tout ensemble", "tout ensemble, bords 3", "image 0.9", "simple:peinture.gdshader", "sans lumiere peinte", "sans texture"]
const LIEUX := [["foret", Vector3(-19, 7.6, 11), -0.9], ["toundra", Vector3(1.5, 0, 25), 0.3], ["falaises", Vector3(12, 0, 34), 0.2], ["vallee", Vector3(1.5, 0, 21), 0.25], ["foret", Vector3(-12, 0, 15), 0.5], ["foret", Vector3(-28, 16.7, -50), -0.6], ["marais", Vector3(22, 0, 12), 0.3], ["plateau", Vector3(6, 0.2, 40), 0.1], ["volcan", Vector3(1, 0, -12), 0.3], ["falaises", Vector3(12, 0, 34), 0.2], ["desert", Vector3(1, 0, 9), 0.2], ["archipel", Vector3(0, 1, -66), 3.2], ["coeur", Vector3(0, 0.2, 10), 0.0]]
const AILLEURS := [["foret", Vector3(-28, 16.7, -50), -0.6], ["marais", Vector3(22, 0, 12), 0.3], ["plateau", Vector3(6, 0.2, 40), 0.1], ["toundra", Vector3(1.5, 0, 25), 0.3], ["volcan", Vector3(1, 0, -12), 0.3], ["falaises", Vector3(12, 0, 34), 0.2], ["desert", Vector3(1, 0, 9), 0.2], ["archipel", Vector3(0, 1, -66), 3.2], ["coeur", Vector3(0, 0.2, 10), 0.0]]
# Mesure dans un vrai casque (outils/casque.sh) : au village puis en foret, on enleve une chose a la fois et on note le temps de la carte graphique et du processeur.
# Resultats : lignes MESURE du journal, et user://mesures.txt
var j: Jeu; var v: Vr; var x: Object; var ecr: Viewport; var L: Array[String] = []; var env: Environment; var mats: Array = []; var passes := {}; var seuls := Array(OS.get_environment("SEULS").split(",", false))
var fixe: Variant = null   # la vue mesuree : toujours la meme, que le casque soit porte, pose ou de travers
func _process(_dt: float) -> void:
	if fixe == null: return
	v.global_transform = (fixe as Transform3D) * v.cam.transform.affine_inverse(); v.voile.visible = false
	v.page = v.cam.transform; v.page.origin /= v.world_scale; v.page = v.page * Transform3D(Basis(), Vector3(0, -0.22, -1.45)); if v.couche: v.couche.transform = v.page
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
var liss := 2; var simple: Shader; var vrais := {}
var copies := {}
func _variante(mot: String, oui: bool) -> void: # le meme dessin, avec un morceau en moins (#define en tete)
	for m: ShaderMaterial in mats:
		if oui:
			vrais[m] = m.shader; var c: String = m.shader.code; if "lumiere.gdshaderinc" not in c and "peinture.gdshaderinc" not in c: continue
			if not copies.has([m.shader, mot]): var s := Shader.new(); s.code = c.replace("shader_type spatial;", "shader_type spatial;\n#define " + mot + "\n"); copies[[m.shader, mot]] = s
			m.shader = copies[[m.shader, mot]]
		elif vrais.has(m): m.shader = vrais[m]
func _simple(oui: bool, seul := "") -> void:
	if simple == null: simple = Shader.new(); simple.code = "shader_type spatial; render_mode specular_disabled; void fragment() { ALBEDO = COLOR.rgb; ROUGHNESS = 1.0; }"
	for m: ShaderMaterial in mats:
		if oui and (seul == "" or m.shader.resource_path.get_file() == seul): vrais[m] = m.shader; m.shader = simple
		elif not oui and vrais.has(m): m.shader = vrais[m]; vrais.erase(m)
func _fov(n: int) -> void: if x: ecr.vrs_mode = Viewport.VRS_XR if n > 0 else Viewport.VRS_DISABLED; x.foveation_dynamic = false; x.foveation_level = n
func regler(c: String, oui: bool) -> void:
	if c.begins_with("image 1") and c.ends_with("x"): # taille de l'image et lissage
		if x: x.render_target_size_multiplier = float(c.substr(6, 4)) if oui else 1.0
		ecr.msaa_3d = Viewport.MSAA_2X if c.ends_with("2x") and oui else Viewport.MSAA_4X; return
	if c.begins_with("simple:"): _simple(oui, c.substr(7)); return
	if c == "sol avant":
		for m: ShaderMaterial in mats: if m.shader.resource_path.ends_with("terrain.gdshader"): m.render_priority = 0 if oui else 50
		return
	if c.begins_with("tout ensemble"):
		for q in ["plantes sans lampes", "3 lampes", "encre des arbres a 35 m"]: regler(q, oui)
		if c.ends_with("3"): _fov(3 if oui else 2)
		return
	if c == "plantes sans lampes":
		for n in _herbes(): n.layers = 2 if oui else 1
		for l: Light3D in j.find_children("*", "OmniLight3D", true, false): l.light_cull_mask = 1 if oui else 0xFFFFFFFF
		return
	if c.ends_with(" lampes") and c.length() == 8:
		var ls := get_tree().get_nodes_in_group("lampes"); var u: Vector3 = j.heros.global_position; ls.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.global_position.distance_squared_to(u) < b.global_position.distance_squared_to(u))
		if oui:
			var q := 0
			for l: Light3D in ls:
				if not l.visible: continue
				q += 1; if q > int(c): l.visible = false; l.set_meta("cache_mesure", true)
		else: for l: Light3D in ls: if l.has_meta("cache_mesure"): l.visible = true; l.remove_meta("cache_mesure")
		return
	if c == "encre des arbres a 35 m":
		for n in _herbes():
			if n.is_in_group("encres") or not (n.material_override is ShaderMaterial) or n.material_override.next_pass == null and not n.has_meta("avant_nu"): continue
			if oui and not (n.global_transform * n.get_aabb()).grow(35.0).has_point(v.cam.global_position): n.set_meta("avant_nu", n.material_override); n.material_override = _nu(n.material_override)
			elif not oui and n.has_meta("avant_nu"): n.material_override = n.get_meta("avant_nu"); n.remove_meta("avant_nu")
		return
	if c == "ombres a 16 m": j.monde.soleil.directional_shadow_max_distance = 16.0 if oui else 24.0; return
	if c == "image 0.9": if x: x.render_target_size_multiplier = 0.9 if oui else 1.0
	if c == "image 0.9": return
	if c == "sol plein":
		for n in j.monde.get_children(): if n is MeshInstance3D and n.mesh in j.monde.cuit.morceaux: n.lod_bias = 100.0 if oui else 0.5
		return
	if c == "sans lampes":
		for l: Light3D in j.find_children("*", "OmniLight3D", true, false):
			if oui and l.visible: l.visible = false; l.set_meta("cache_mesure", true)
			elif not oui and l.has_meta("cache_mesure"): l.visible = true; l.remove_meta("cache_mesure")
		return
	if c == "ombres dures": RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_HARD if oui else RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW); return
	if c == "sans brume": j.monde.env.fog_enabled = not oui; return
	if c == "sans transparents":
		for n in j.find_children("*", "GeometryInstance3D", true, false):
			if oui and n.visible and ((n.material_override is StandardMaterial3D and n.material_override.transparency != 0) or (n.material_override is ShaderMaterial and "ALPHA" in n.material_override.shader.code)): n.visible = false; n.set_meta("cache_mesure", true)
			elif not oui and n.has_meta("cache_mesure"): n.visible = true; n.remove_meta("cache_mesure")
		return
	if c == "texture brute":
		if oui: var im: Image = load("res://images/traits.png").get_image(); im.clear_mipmaps(); brut = ImageTexture.create_from_image(im)
		for m in mats: if m.get_shader_parameter("traits"): m.set_shader_parameter("traits", brut if oui else load("res://images/traits.png"))
		return
	match c:
		"bords 1": _fov(1 if oui else 2)
		"bords 3": _fov(3 if oui else 2)
		"bords 0": _fov(0 if oui else 2)
		"lissage 2x": ecr.msaa_3d = (Viewport.MSAA_2X if oui else liss) as Viewport.MSAA
		"lissage 4x": ecr.msaa_3d = (Viewport.MSAA_4X if oui else liss) as Viewport.MSAA
		"sans lissage": ecr.msaa_3d = (Viewport.MSAA_DISABLED if oui else liss) as Viewport.MSAA
		"matieres simples": _simple(oui)
		"sans lumiere peinte": _variante("SANS_LUMIERE", oui)
		"sans texture": _variante("SANS_TEXTURE", oui)
		"couleur, bords 2, 2x": for k in ["sans reglage de couleur", "bords 2", "lissage 2x"]: regler(k, oui)
		"couleur, bords 3, 2x": for k in ["sans reglage de couleur", "bords 3", "lissage 2x"]: regler(k, oui)
		"sans ombres": j.monde.soleil.shadow_enabled = not oui
		"sans panneau":
			if v.couche: v.couche.visible = not oui
			else: v.ecran.visible = not oui
			j.hud.set_process(not oui)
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
	Etat.fichier = "user://mesure_partie.json"; AudioServer.set_bus_mute(0, true); process_mode = PROCESS_MODE_ALWAYS; process_priority = 50
	j = load("res://jeu.tscn").instantiate(); add_child(j); v = j.vr; ecr = get_viewport(); x = XRServer.find_interface("OpenXR") if v and v.reel else null
	if x: x.render_target_size_multiplier = 1.0; if x.has_method("set_gpu_level"): x.set_gpu_level(2); x.set_cpu_level(2)
	for q in Empreintes.TOUT: Etat.apprendre(q)
	RenderingServer.viewport_set_measure_render_time(ecr.get_viewport_rid(), true); RenderingServer.viewport_set_measure_render_time(v.vue.get_viewport_rid(), true)
	for i in 90: await get_tree().process_frame
	if OS.get_environment("DETAIL") != "": await detail(); get_tree().quit(); return
	dire("casque %s, image %s, finesse %d" % [OS.get_model_name(), x.get_render_target_size() if x else ecr.get_visible_rect().size, Etat.finesse])
	for lieu in LIEUX: # une chose a la fois, a taille d'image fixe
		j.charger(lieu[0], lieu[1]); j.joue = true; j.hud.ecran = ""; j.hud.lignes = []; j.heros.bloque = true; v.cap = lieu[2]; v.recentrer(); env = j.monde.env; fixe = null
		await attendre(0.4); v.set_process(false); var h: Vector3 = j.heros.global_position; var oeil := h + Vector3(sin(lieu[2]), 0, cos(lieu[2])) * 5.6 + Vector3.UP * 4.4; fixe = Transform3D(Basis(), oeil).looking_at(h + Vector3.UP * 1.2)
		await attendre(1.1); _materiaux(); _fov(2); liss = Viewport.MSAA_2X; ecr.msaa_3d = liss as Viewport.MSAA; dire("--- " + lieu[0])
		print("MESURE lampes ", get_tree().get_nodes_in_group("lampes").filter(func(l: Light3D) -> bool: return l.is_visible_in_tree()).map(func(l: Light3D) -> String: return "%.0f m/%.0f" % [l.global_position.distance_to(v.cam.global_position), (l as OmniLight3D).omni_range])); print("MESURE ouverts ", get_tree().get_nodes_in_group("ouvrables").filter(func(g: GeometryInstance3D) -> bool: return g.material_override == g.get_meta("ouvre")).size())
		for c in (CHOSES if lieu in LIEUX.slice(0, 3) else ["tel quel", "sans lampes", "tout ensemble, bords 3"]): if seuls.is_empty() or c in seuls: await mesurer(c)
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
	while Time.get_ticks_usec() - t0 < 2000000:
		await get_tree().process_frame; n += 1; g += RenderingServer.viewport_get_measured_render_time_gpu(r); gh += RenderingServer.viewport_get_measured_render_time_gpu(h); p += RenderingServer.viewport_get_measured_render_time_cpu(r) + RenderingServer.viewport_get_measured_render_time_cpu(h) + RenderingServer.get_frame_setup_time_cpu()
	pr = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0; ph = Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0; var s := (Time.get_ticks_usec() - t0) / 1000000.0
	dire("%-34s %5.1f images/s, carte %5.2f ms + panneau %5.2f, dessin %5.2f ms, scripts %5.2f (pire), physique %5.2f (pire), %d appels, %d k triangles" % [c, n / s, g / n, gh / n, p / n, pr, ph, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	regler(c, false)
