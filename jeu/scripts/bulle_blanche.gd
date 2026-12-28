class_name BulleBlanche extends Node3D
# Boule de Blanc crachee en cloche ; un rond montre ou elle va tomber. Une peinture l'arrete.
var m; var vit := Vector3.ZERO; var reste := 0.0; var boule: MeshInstance3D; var rond: MeshInstance3D; var t := 0.0
static func uni(c: Color) -> StandardMaterial3D: var x := StandardMaterial3D.new(); x.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; x.albedo_color = c; return x
func tirer(de: Vector3, a: Vector3, duree: float) -> void:
	global_position = de; reste = duree; a.y = maxf(m.hauteur(a.x, a.z), m.eau); vit = (a - de) / duree; vit.y = (a.y - de.y) / duree + 0.5 * 14.0 * duree
	boule = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.48; s.height = 0.96; boule.mesh = s; boule.material_override = uni(Color("#f4f1ff")); add_child(boule)
	var co := MeshInstance3D.new(); var g := s.duplicate(); g.radius = 0.55; g.height = 1.1; g.flip_faces = true; co.mesh = g; co.material_override = uni(Color("#2b1220")); boule.add_child(co)
	rond = MeshInstance3D.new(); rond.top_level = true; var to := TorusMesh.new(); to.inner_radius = 0.95; to.outer_radius = 1.12; rond.mesh = to; rond.material_override = uni(Color("#ff4f8b")); add_child(rond); rond.global_position = a + Vector3.UP * 0.06
func _physics_process(dt: float) -> void:
	t += dt; reste -= dt; vit.y -= 14.0 * dt; global_position += vit * dt; boule.scale = Vector3(1.0 + sin(t * 18.0) * 0.08, 1.0 - sin(t * 18.0) * 0.08, 1.0); rond.scale = Vector3.ONE * (0.8 + 0.2 * clampf(1.0 - reste, 0.0, 1.0))
	var h: Heros = m.heros
	for o in get_tree().get_nodes_in_group("liable"): if o is Objet and o.copie and not o.mort and (o.global_position + Vector3.UP * 0.6).distance_to(global_position) < 1.05: _eclater(); return
	if (h.global_position + Vector3.UP * 0.7).distance_to(global_position) < 0.95: h.blesser(1, global_position - vit.normalized() * Vector3(1, 0, 1)); _eclater(); return
	if reste <= 0.0:
		if Vector2(h.global_position.x - global_position.x, h.global_position.z - global_position.z).length() < 1.0 and absf(h.global_position.y - rond.global_position.y) < 1.2: h.blesser(1, global_position)
		_eclater()
func _eclater() -> void: m.eclaboussure(global_position, Color("#f4f1ff"), 12); Sons.jouer("pouf", global_position, 0.7); queue_free()
