extends Node3D
# Montre des modeles cote a cote : godot res://tools/vitrine.tscn -- colonnes sortie nom1 nom2:taille ...
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var col := int(a[0]); var n := a.size() - 2; var li := int(ceil(n / float(col))); var pas := 3.2
	RenderingServer.global_shader_parameter_set("bord_monde", 9999.0)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("#6fa9b8"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#a7a0ea"); e.ambient_light_energy = 0.7; we.environment = e; add_child(we)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-42, -35, 0); s.light_color = Color("#fff0cc"); s.light_energy = 0.86; s.shadow_enabled = true; add_child(s)
	for i in n:
		var q := a[i + 2].split(":"); var o := Modele.creer(q[0], 0.0, 0.02); add_child(o); var b := AABB(); var un := true
		for m in Modele.maillages(o): var x := m.transform * m.get_aabb(); b = x if un else b.merge(x); un = false
		var k := (float(q[1]) if q.size() > 1 else 2.5) / maxf(b.size.y, maxf(b.size.x, b.size.z)); o.scale = Vector3.ONE * k; o.rotation.y = 0.5
		o.position = Vector3((i % col - (col - 1) / 2.0) * pas, (li - 1 - i / col) * pas * 1.0 - b.position.y * k, 0)
		if q[0] == "grandlampe": o.get_node("dort").visible = false
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = li * pas + 0.4; add_child(c); c.position = Vector3(0, (li - 1) * pas / 2 + 1.25 + 7, 18); c.look_at(Vector3(0, (li - 1) * pas / 2 + 1.25, 0)); c.make_current()
	for i in 12: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(a[1], 0.92); print("VITRINE"); get_tree().quit()
