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
	for m in maillages(n):
		var l := 0.0
		if m.name.begins_with("flamme"): l = 0.9
		elif nom == "champilampe" and m.name == "chapeau": l = 0.55
		elif nom in ["ambre", "main"]: l = 0.35
		m.material_override = mat(vent, l, 0.0 if l > 0.8 else contour)
	if nom == "graine": n.get_node("tige").scale.y = 0.25; for i in 3: n.get_node("pousse%d" % i).visible = false
	return n
static func effacable(n: Node3D, contour: float) -> void: # s'ouvre en pointilles devant Ougo
	for m in maillages(n): m.material_override = mat(0.0015 if m.name == "arbre" else 0.0, 0.0, contour, 0.0, true)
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
