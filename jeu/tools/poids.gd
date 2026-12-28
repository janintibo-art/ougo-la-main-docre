extends Node
# qui pese dans une vue : godot res://tools/poids.tscn -- terre x z
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var j: Jeu = load("res://jeu.tscn").instantiate(); add_child(j); j.auto = true
	var p := Vector3(float(a[1]), float(a[3]) if a.size() > 3 and a[3].is_valid_float() else 0.0, float(a[2])); j.charger(a[0], p); for i in 5: await get_tree().process_frame
	var t := {}
	for g in j.monde.find_children("*", "GeometryInstance3D", true, false):
		var m: Mesh = g.multimesh.mesh if g is MultiMeshInstance3D and g.multimesh else (g.mesh if g is MeshInstance3D else null)
		if m == null or not g.is_visible_in_tree(): continue
		var bb: AABB = g.global_transform * g.get_aabb(); if bb.grow(30.0).has_point(p) == false: continue
		var n := 0
		for s in m.get_surface_count(): n += (m.surface_get_array_index_len(s) if m is ArrayMesh else 300) / 3
		var k: int = g.multimesh.instance_count if g is MultiMeshInstance3D else 1; var nom: String = m.resource_path.get_file() if m.resource_path != "" else str(m.resource_name); var pere: Node = g; while nom == "" and pere: nom = pere.scene_file_path.get_file(); pere = pere.get_parent()
		if nom == "": nom = g.name
		var o: Array = t.get(nom, [0, 0, 0]); o[0] += n * k; o[1] += k; o[2] += int(g.cast_shadow != 0) * n * k; t[nom] = o
	var l := t.keys(); l.sort_custom(func(x, y): return t[x][0] > t[y][0])
	for x in l.slice(0, 16): print("POIDS %-34s %5d k triangles, %4d pieces, ombre %5d k" % [x, t[x][0] / 1000, t[x][1], t[x][2] / 1000])
	get_tree().quit()
