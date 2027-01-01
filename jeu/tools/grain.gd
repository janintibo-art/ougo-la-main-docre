extends Node
# Le decor grouille-t-il quand la tete bouge a peine ? La vue tourne de moins d'un pixel a la fois ; on suit l'ecart avec la meme image calculee seize fois plus fine.
# GRAIN : grouillement (combien cet ecart change d'une image a l'autre) et flou (combien il reste en moyenne), sur 255
const ESSAIS := [[1.0, 2, true], [1.0, 2, false], [1.0, 1, true], [1.2, 2, true], [1.2, 1, true], [1.35, 1, true]]   # taille de l'image, lissage (1 = 2x, 2 = 4x), texture avec ses versions reduites
func _ready() -> void:
	Etat.fichier = "user://essai.json"; AudioServer.set_bus_mute(0, true); var j: Jeu = load("res://jeu.tscn").instantiate(); add_child(j); j.auto = true; j.hud.ecran = ""; j.hud.lignes = []
	var t := Vector2i(840, 880); var vue := func(k: float, lis: int) -> Array:
		var sv := SubViewport.new(); sv.size = Vector2i(Vector2(t) * k); sv.msaa_3d = lis as Viewport.MSAA; sv.world_3d = get_viewport().world_3d; sv.mesh_lod_threshold = get_viewport().mesh_lod_threshold * k; sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(sv); var c := Camera3D.new(); c.fov = 48; c.far = 500; sv.add_child(c); return [sv, c]
	var ref: Array = vue.call(4.0, 2); var vues := ESSAIS.map(func(e: Array) -> Array: return vue.call(e[0], e[1])); get_viewport().disable_3d = true
	var net: Texture2D = load("res://images/traits.png"); var im := net.get_image(); im.clear_mipmaps(); var brut := ImageTexture.create_from_image(im); var tot := {}
	for v in [["vallee", Vector3(1.5, 0, 21), 0.3], ["toundra", Vector3(1.5, 0, 25), 0.3], ["desert", Vector3(1, 0, 9), 0.2]]:
		j.charger(v[0], v[1]); j.heros.bloque = true; var p := j.heros.position + Vector3(sin(v[2]) * 5.6, 4.4, cos(v[2]) * 5.6)
		for i in 60: await get_tree().process_frame
		Engine.time_scale = 0.0; var mats := {}
		for g in j.find_children("*", "GeometryInstance3D", true, false): if g.material_override is ShaderMaterial and g.material_override.get_shader_parameter("traits"): mats[g.material_override] = 1
		var base := Transform3D(Basis(), p).looking_at(j.heros.position + Vector3.UP * 1.5); var som := []; var car := []
		for e in ESSAIS: var z := PackedFloat32Array(); z.resize(t.x * t.y / 7); som.append(z); car.append(z.duplicate())
		for pas in 6:
			var tr := base * Transform3D(Basis(Vector3.UP, deg_to_rad(pas * 0.021)) * Basis(Vector3.RIGHT, deg_to_rad(pas * 0.013)), Vector3.ZERO); ref[1].global_transform = tr
			for c in vues: c[1].global_transform = tr
			var imgs := []
			for mode in [true, false]:
				for m: ShaderMaterial in mats: m.set_shader_parameter("traits", net if mode else brut)
				for i in 3: await get_tree().process_frame
				await RenderingServer.frame_post_draw
				if mode: var b: Image = ref[0].get_texture().get_image(); b.resize(t.x * 2, t.y * 2, Image.INTERPOLATE_BILINEAR); b.resize(t.x, t.y, Image.INTERPOLATE_BILINEAR); b.convert(Image.FORMAT_L8); imgs.append(b.get_data())
				for k in ESSAIS.size():
					if ESSAIS[k][2] != mode: continue
					var a: Image = vues[k][0].get_texture().get_image(); a.resize(t.x, t.y, Image.INTERPOLATE_BILINEAR); a.convert(Image.FORMAT_L8); var da := a.get_data(); var s: PackedFloat32Array = som[k]; var q: PackedFloat32Array = car[k]
					for i in s.size(): var d := float(da[i * 7] - imgs[0][i * 7]); s[i] += d; q[i] += d * d
					som[k] = s; car[k] = q
		for k in ESSAIS.size():
			var gr := 0.0; var fl := 0.0
			for i in som[k].size(): var mo: float = som[k][i] / 6.0; gr += sqrt(maxf(0.0, car[k][i] / 6.0 - mo * mo)); fl += absf(mo)
			gr /= som[k].size(); fl /= som[k].size(); print("GRAIN %-8s image %.2f, lissage %dx, texture %s : grouillement %.2f, flou %.2f" % [v[0], ESSAIS[k][0], ESSAIS[k][1] * 2, "reduite" if ESSAIS[k][2] else "brute  ", gr, fl])
		Engine.time_scale = 1.0
	get_tree().quit()
