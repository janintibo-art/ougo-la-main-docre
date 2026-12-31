extends Node
# Les lettres du menu restent-elles pareilles quand la tete bouge a peine ? (faux_casque) Un pixel de casque vaut environ 1/16 de degre.
func _ready() -> void:
	Etat.fichier = "user://essai.json"; AudioServer.set_bus_mute(0, true); var tete := XRPositionalTracker.new(); tete.name = "head"; tete.type = XRServer.TRACKER_HEAD; XRServer.add_tracker(tete); var pose := func(t: Transform3D) -> void: tete.set_pose("default", t, Vector3.ZERO, Vector3.ZERO, XRPose.XR_TRACKING_CONFIDENCE_HIGH)
	pose.call(Transform3D(Basis(), Vector3(0, 1.6, 0))); var j: Jeu = load("res://jeu.tscn").instantiate(); add_child(j); j.auto = true
	for i in 120: await get_tree().process_frame
	var fige: Transform3D = j.vr.ecran.global_transform; j.vr.set_process(false); var c: Camera3D = Camera3D.new(); c.fov = 70; add_child(c); c.global_transform = j.vr.cam.global_transform; c.current = true
	var plein := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(40, 40); plein.mesh = q; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color("#7a6a60"); plein.material_override = m; add_child(plein); plein.global_transform = c.global_transform.translated_local(Vector3(0, 0, -9))
	j.vr.ecran.global_transform = fige; var base := c.global_transform; var z: Rect2 = j.hud.zones[1]; j.hud.set_process(false); var avant: PackedFloat32Array = []; var saut := 0.0; var n := 24; var tot := 0
	for i in n:
		c.global_transform = base * Transform3D(Basis(Vector3.UP, deg_to_rad(i * 0.021)) * Basis(Vector3.RIGHT, deg_to_rad(i * 0.013)), Vector3.ZERO); await get_tree().process_frame; await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image(); var cols: PackedFloat32Array = []   # l'encre de chaque lettre : quarante tranches le long du mot
		var u := func(p: Vector2) -> Vector2: return c.unproject_position(fige * Vector3((p.x / 1600 - 0.5) * 1.6, (0.5 - p.y / 900) * 0.9, 0)) * im.get_width() / get_viewport().get_visible_rect().size.x
		var h: Vector2 = u.call(z.position + Vector2(60, 12)); var b: Vector2 = u.call(z.end - Vector2(60, 12)); var w := (b.x - h.x) / 20.0
		for k in 20:
			var s := 0.0
			for y in range(int(h.y), int(b.y)):
				for x in range(int(h.x + k * w) - 1, int(h.x + (k + 1) * w) + 2): var f := clampf(minf(x + 1.0, h.x + (k + 1) * w) - maxf(x, h.x + k * w), 0.0, 1.0); s += (1.0 - im.get_pixel(x, y).get_luminance()) * f
			cols.append(s)
		if i > 0: for k in 20: saut += absf(cols[k] - avant[k]); tot += 1
		avant = cols
		if i == 7: im.get_region(Rect2i(Vector2i(h) - Vector2i(70, 110), Vector2i(260, 220))).save_png(ProjectSettings.globalize_path("res://").path_join("../outils/journaux/lettres_%s.png" % OS.get_environment("NOM")))
	print("LETTRES %s : l'encre d'une lettre change de %.3f par image" % [OS.get_environment("NOM"), saut / tot]); get_tree().quit()
