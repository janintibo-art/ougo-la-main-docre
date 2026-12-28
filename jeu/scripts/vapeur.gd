class_name Vapeur extends MultiMeshInstance3D
# Petits nuages opaques : la colonne d'un geyser, un rideau, une fuite. Rien de transparent, un casque seul les dessine sans peine.
var haut := 0.0; var rayon := 0.42; var large := 0.0; var vite := 3.2; var t := randf() * 5.0; var gros := 1.0
static var forme: Mesh
static func creer(n: int, r := 0.42, l := 0.0) -> Vapeur: # l : largeur d'un rideau, 0 pour une colonne
	if forme == null: forme = Modele.maillage("nuage")
	var v := Vapeur.new(); v.rayon = r; v.large = l; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = forme; mm.instance_count = n; v.multimesh = mm; v.material_override = Modele.mat(0.0, 0.10, 0.02); v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	v.custom_aabb = AABB(Vector3(-l / 2.0 - 1.5, -0.5, -1.5), Vector3(l + 3.0, 14.0, 3.0)); v.visible = false; return v
func _process(dt: float) -> void:
	t += dt; visible = haut > 0.08
	if not visible: return
	var c := get_viewport().get_camera_3d(); if c and c.global_position.distance_to(global_position) > 75.0: return
	var n := multimesh.instance_count; var pres := c != null and c.global_position.distance_to(global_position + Vector3.UP * minf(haut, 1.5)) < 2.2
	for i in n:
		var k := fposmod(i * 0.618034 + t * vite / maxf(haut, 1.0), 1.0); var a := i * 2.4 + t * 0.8; var s := gros * (0.45 + 0.65 * k) * clampf(k * 9.0, 0.05, 1.0) * clampf((1.0 - k) * 7.0, 0.05, 1.0) * (0.45 if pres else 1.0); var p := Vector3(cos(a) * rayon * (0.35 + 0.65 * k), k * haut, sin(a) * rayon * (0.35 + 0.65 * k))
		if large > 0.0: p.x = ((i + 0.5) / n - 0.5) * large + sin(a) * 0.25; p.z = cos(a) * 0.22; s *= 1.25
		multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * s), p))
