extends SceneTree
# triangles de chaque modele et de ses versions simplifiees : godot --headless -s res://tools/compte.gd
func _init() -> void:
	var l := []
	for f in DirAccess.get_files_at("res://modeles"):
		if not f.ends_with(".glb"): continue
		var n: Node = load("res://modeles/" + f).instantiate(); var tot := 0; var bas := 0; var ds := []
		for m in n.find_children("*", "MeshInstance3D", true, false):
			for s in m.mesh.get_surface_count():
				var d := RenderingServer.mesh_get_surface(m.mesh.get_rid(), s); var t: int = d.index_count / 3; tot += t; var o := 2 if d.vertex_count <= 65536 else 4; var lo := []
				for x in d.get("lods", []): lo.append([snappedf(x.edge_length, 0.01), x.index_data.size() / o / 3])
				bas += lo[-1][1] if lo.size() else t; ds.append(lo)
		l.append([tot, bas, f, ds if tot > 2500 else []])
	l.sort_custom(func(a, b): return a[0] > b[0]); for x in l: print("TRI ", x)
	quit()
