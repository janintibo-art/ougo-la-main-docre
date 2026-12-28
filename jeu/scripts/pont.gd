class_name Pont extends StaticBody3D
# Pont de lianes entre deux points : peint par Ougo (liane-pont) ou deja la, au village.
var m; var id := "lianepont"; var copie := true; var mort := false; var a := Vector3.ZERO; var b := Vector3.ZERO
var planches: MultiMeshInstance3D; var n := 0; var t := 0.0
func _ready() -> void:
	collision_layer = 4; collision_mask = 0; var d := b - a; var l := d.length(); global_position = a; n = maxi(2, roundi(l / 0.5))
	var c := CollisionShape3D.new(); c.shape = Mecanisme.boite(Vector3(1.6, 0.16, l)); var base := Basis.looking_at(-d.normalized()); c.transform = Transform3D(base, d / 2.0 - base.y * 0.08); add_child(c)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Modele.maillage("maille"); mm.instance_count = n
	for i in n: var k := (i + 0.5) / n; mm.set_instance_transform(i, Transform3D(base.scaled_local(Vector3(1, 1, l / n / 0.5)), d * k + Vector3.DOWN * sin(k * PI) * 0.05))
	planches = MultiMeshInstance3D.new(); planches.multimesh = mm; planches.material_override = Modele.mat(0.0, 0.0, 0.016); add_child(planches)
	if copie: planches.set_instance_shader_parameter("empreinte", 1.0); mm.visible_instance_count = 0; add_to_group("ponts")
	set_process(copie)
func _process(dt: float) -> void: # il se deroule d'une rive a l'autre
	t += dt; planches.multimesh.visible_instance_count = mini(n, int(t * 45.0) + 1); if t * 45.0 > n: set_process(false)
func plus_pres(p: Vector3) -> Vector3: return Geometry3D.get_closest_point_to_segment(p, a, b)
func effacer() -> void:
	if mort: return
	mort = true; collision_layer = 0; for g in get_groups(): remove_from_group(g)
	for i in 4: m.eclaboussure(a.lerp(b, (i + 0.5) / 4.0) + Vector3.UP * 0.2, Color("#ff6a20"), 7)
	queue_free()
