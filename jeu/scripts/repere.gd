class_name Repere extends Node3D
# Montre ou partira la liane : des perles vertes montent de la main d'Ougo jusqu'a un anneau autour de la cible. Se voit aussi au casque.
const PERLES := 14
var anneau: MeshInstance3D; var perles: MultiMeshInstance3D; var t := 0.0; var k := 0.0

func _ready() -> void:
	top_level = true; visible = false
	var to := TorusMesh.new(); to.inner_radius = 0.86; to.outer_radius = 1.0; to.rings = 28; to.ring_segments = 8; anneau = _dessin(MeshInstance3D.new(), 0.04); anneau.mesh = to; add_child(anneau)
	var s := SphereMesh.new(); s.radius = 0.085; s.height = 0.17; s.radial_segments = 8; s.rings = 4
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = s; mm.instance_count = PERLES; perles = _dessin(MultiMeshInstance3D.new(), 0.03); perles.multimesh = mm; perles.custom_aabb = AABB(Vector3.ONE * -12.0, Vector3.ONE * 24.0); add_child(perles)
func _dessin(n: GeometryInstance3D, trait_: float) -> GeometryInstance3D:
	var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.albedo_color = Color("#7dffb0")
	var b := StandardMaterial3D.new(); b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; b.albedo_color = Color("#2b1220"); b.cull_mode = BaseMaterial3D.CULL_FRONT; b.grow = true; b.grow_amount = trait_; a.next_pass = b
	n.material_override = a; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return n
func suivre(dt: float, de: Vector3, cible: Node3D) -> void:
	t += dt; visible = cible != null
	if cible == null: k = 0.0; return
	k = move_toward(k, 1.0, dt * 4.0); var c := cible.global_position + Vector3.UP * (0.0 if cible.is_in_group("vole") else 0.5); global_transform = Transform3D(Basis.IDENTITY, de)
	var r := (1.5 if cible is Mecanisme else 1.25) * k * (1.0 + sin(t * 5.0) * 0.07); var cam := get_viewport().get_camera_3d(); var v := (cam.global_position - c) if cam else Vector3.BACK
	if v.length() < 0.1: v = Vector3.BACK
	var x := (Vector3.UP if absf(v.normalized().y) < 0.95 else Vector3.RIGHT).cross(v).normalized()   # l'anneau fait toujours face a qui regarde
	anneau.global_transform = Transform3D(Basis(x * r, v.normalized() * r, x.cross(v.normalized()) * r), c)
	var vers := c - de; var l := maxf(vers.length() - r, 0.3); var d := vers.normalized()
	for i in PERLES: var q := fposmod((i + t * 2.6) / PERLES, 1.0); perles.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(0.01, k * minf(1.0, minf(q, 1.0 - q) * 9.0))), d * l * q + Vector3.DOWN * sin(q * PI) * 0.35))
