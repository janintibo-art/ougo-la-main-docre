extends RefCounted
# Ajoute aux dalles du sol des versions de plus en plus simples, pour le lointain. Seul le dessin change : les collisions gardent la forme entiere.
# La teinte (chemins, sable, glace) compte comme du relief : un chemin sur sol plat garde donc ses bords.
const POIDS := 1.2
static func ajouter(c: TerrainCuit) -> void:
	var neufs: Array[ArrayMesh] = []
	for m: ArrayMesh in c.morceaux:
		var t := m.surface_get_arrays(0); var faux := t.duplicate(); var vs: PackedVector3Array = t[Mesh.ARRAY_VERTEX].duplicate(); var cs: PackedColorArray = t[Mesh.ARRAY_COLOR]
		for i in vs.size(): vs[i].y += POIDS * (cs[i].r - cs[i].g * 1.3 + cs[i].b * 0.7 - cs[i].a * 1.6)
		faux[Mesh.ARRAY_VERTEX] = vs; var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, faux); im.generate_lods(60.0, 0.0, []); var lods := {}
		for l in im.get_surface_lod_count(0): lods[im.get_surface_lod_size(0, l)] = im.get_surface_lod_indices(0, l)
		var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t, [], lods); neufs.append(am)
	c.morceaux = neufs
