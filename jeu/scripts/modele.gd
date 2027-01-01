class_name Modele
# Charge un modele Blender et lui donne la peinture et le contour a l'encre.
static var mats := {}
static func mat(vent := 0.0, lueur := 0.0, contour := 0.016, teinte := 0.0, arbre := false) -> ShaderMaterial:
	var k := [vent, lueur, contour, teinte, arbre]
	if mats.has(k): return mats[k]
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/peinture_arbre.gdshader") if arbre else preload("res://shaders/peinture.gdshader")
	m.set_shader_parameter("traits", preload("res://images/traits.png")); m.set_shader_parameter("vent", vent); m.set_shader_parameter("lueur", lueur); m.set_shader_parameter("teinte_instance", teinte)
	if contour > 0.0:
		var c := ShaderMaterial.new(); c.shader = preload("res://shaders/contour_arbre.gdshader") if arbre else preload("res://shaders/contour.gdshader"); c.set_shader_parameter("largeur", contour); c.set_shader_parameter("vent", vent); m.next_pass = c
	mats[k] = m; return m

static func creer(nom: String, vent := 0.0, contour := 0.016) -> Node3D:
	var n: Node3D = (load("res://modeles/%s.glb" % nom) as PackedScene).instantiate()
	if nom == "ptero": n.add_child((load("res://modeles/meche.glb") as PackedScene).instantiate())   # la meche de travers de Bout-de-Plume
	if nom == "nuagedodu": n.get_node("paupieres").visible = false
	if nom == "galetboudeur": n.get_node("sourit").visible = false; n.get_node("dort").visible = false
	for m in maillages(n):
		var l := 0.0
		if m.name.begins_with("flamme"): l = 0.9
		elif nom == "champilampe" and m.name == "chapeau": l = 0.55
		elif nom in ["ambre", "main"]: l = 0.35
		m.material_override = mat(vent, l, 0.0 if l > 0.8 else contour)
		if nom in OUVRENT and l < 0.8: var plein: ShaderMaterial = m.material_override; m.material_override = mat(vent, l, contour, 0.0, true); if Etat.finesse < 2: ouvrable(m, plein)
		if Etat.finesse < 2 and nom == "geant": m.set_meta("entier", m.mesh); m.mesh = allege(m.mesh, 3 if m.name == "arbre" else 1)   # il porte tout un village : on est toujours trop pres pour que le moteur le simplifie de lui-meme
		if Etat.finesse < 2: m.lod_bias = 0.12 if nom == "arbremere" else 0.25 if nom == "geant" else 0.3 if nom in AERIENS else 0.6; if nom in ["geant", "arbremere", "terrasse", "cabane", "igloo", "tronccouche", "hutte", "hutteronde", "huttecote"] or nom in AERIENS: ombre_simple(m, 4 if nom in ["geant", "arbremere"] else 1 if nom == "terrasse" else 2)   # casque seul : formes simplifiees plus tot
	if nom == "graine": n.get_node("tige").scale.y = 0.25; for i in 3: n.get_node("pousse%d" % i).visible = false
	for c: Array in [["os", "flammeb"], ["boutos", "flammeb"], ["coquille", "nez"], ["coquille", "antennes"], ["grillon", "cache"]]: if nom == c[0]: n.get_node(c[1]).visible = false
	if nom == "bulle": var sb := ShaderMaterial.new(); sb.shader = preload("res://shaders/bulle.gdshader"); n.get_node("peau").material_override = sb; n.get_node("peau").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if nom == "glacon": n.get_node("plaque").visible = false
	if nom in ["tortue", "piment"]: n.get_node("eveil").visible = false; if nom == "tortue": n.get_node("braise").visible = false
	return n
const OUVRENT := ["abri", "arche", "cabane", "cagevent", "champilampe", "grandlampe", "cheminee", "cristal", "dentgeante", "epave", "grandevoix", "grandnid", "gueule", "hutte", "huttecoquille", "huttecote", "huttedolmen", "huttepapier", "hutteronde", "igloo", "nidmaison", "oeilorage", "pattechat", "phare", "pierrevoyage", "pilier", "pilotis", "pimentier", "porteur", "sablier", "totem", "totemorage", "totemt", "haiepierre", "vertebregeante", "lampelave", "lampecoquille", "lampeorage", "polypore", "pelotedecor", "arcadenacre", "portevapeur", "arcade", "pagepliee"]   # assez gros pour cacher Ougo : ils s'ouvrent en pointilles devant lui, comme les arbres
const AERIENS := ["nidmaison", "perchoir", "pteroperche", "filetnoeud", "pontcorde", "moulinet", "potence", "potencebasse", "cerfvolant", "kitepiquet", "girouette", "filetcorde", "chaussette"]   # beaucoup de petites pieces, vues de loin
static func effacable(n: Node3D, contour: float) -> void: # s'ouvre en pointilles devant Ougo
	for m in maillages(n): var v := 0.0015 if m.name == "arbre" else 0.0; m.material_override = mat(v, 0.0, contour, 0.0, true); if Etat.finesse < 2: ouvrable(m, mat(v, 0.0, contour))
static func ouvrable(g: GeometryInstance3D, plein: ShaderMaterial) -> void: # casque seul : cette matiere trouee coute tres cher a sa carte graphique, le monde ne la met qu'a ce qui passe devant Ougo
	g.set_meta("ouvre", g.material_override); g.set_meta("plein", plein); g.add_to_group("ouvrables")
static func lampe(l: OmniLight3D) -> void: # casque seul : la peinture dessine elle-meme la lueur (Monde.eclairer), la lampe du moteur ne sert plus qu'a dire ou elle est
	if Etat.finesse < 2: l.add_to_group("lampes")
static func maillages(n: Node) -> Array[MeshInstance3D]:
	var r: Array[MeshInstance3D] = []
	if n is MeshInstance3D: r.append(n)
	for e in n.get_children(): r.append_array(maillages(e))
	return r
static func param(n: Node, nom: String, v: Variant) -> void:
	for m in maillages(n): m.set_instance_shader_parameter(nom, v)
static func maillage(nom: String) -> Mesh:
	var n: Node = (load("res://modeles/%s.glb" % nom) as PackedScene).instantiate(); var m := maillages(n)[0].mesh; n.free(); return m
static func pop(n: Node3D, de := 0.05, duree := 0.35) -> void:
	n.scale = Vector3.ONE * de; var t := n.create_tween(); t.tween_property(n, "scale", Vector3.ONE, duree).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

static var legers := {}
static func allege(a: Mesh, crans: int) -> Mesh: # pour un casque seul : la plante repart d'une forme deja simplifiee (deux ou quatre fois moins de triangles)
	var cle := [a, crans]; if legers.has(cle): return legers[cle]
	var r := ArrayMesh.new()
	for s in a.get_surface_count():
		var d := RenderingServer.mesh_get_surface(a.get_rid(), s); var l: Array = d.get("lods", []); var t := a.surface_get_arrays(s); var c := mini(crans, l.size()); var court: bool = d.vertex_count <= 65536; var suite := {}
		for i in range(maxi(c - 1, 0), l.size()):
			var o: PackedByteArray = l[i].index_data; var ix := PackedInt32Array(); ix.resize(o.size() / (2 if court else 4))
			for q in ix.size(): ix[q] = o.decode_u16(q * 2) if court else o.decode_u32(q * 4)
			if i == c - 1: t[Mesh.ARRAY_INDEX] = ix
			else: suite[float(l[i].edge_length)] = ix
		r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t, [], suite)
	legers[cle] = r; return r
static func ombre_simple(g: GeometryInstance3D, crans := 2) -> void: # l'ombre vient d'une forme tres simple, invisible ; elle seule est redessinee vue du soleil
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var o: GeometryInstance3D
	if g is MultiMeshInstance3D:
		var s: MultiMesh = g.multimesh; var mm := MultiMesh.new(); mm.transform_format = s.transform_format; mm.use_colors = s.use_colors; mm.use_custom_data = s.use_custom_data; mm.mesh = allege(s.mesh, crans); mm.instance_count = s.instance_count
		if s.buffer.size() > 0: mm.buffer = s.buffer
		o = MultiMeshInstance3D.new(); o.multimesh = mm
	else: o = MeshInstance3D.new(); o.mesh = allege(g.get_meta("entier") if g.has_meta("entier") else g.mesh, crans)
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; o.name = "ombre"; o.material_override = mat(0.0, 0.0, 0.0); g.add_child(o)
