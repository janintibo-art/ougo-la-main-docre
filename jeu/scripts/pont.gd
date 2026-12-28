class_name Pont extends StaticBody3D
# Pont de lianes entre deux points : peint par Ougo (liane-pont) ou deja la, au village.
var m; var id := "lianepont"; var copie := true; var mort := false; var a := Vector3.ZERO; var b := Vector3.ZERO
var planches: MultiMeshInstance3D; var n := 0; var t := 0.0; var meche := -1.0; var bout := false; var feu: Node3D   # au-dessus de la lave, la liane brule d'un bout a l'autre
func _ready() -> void:
	collision_layer = 4; collision_mask = 0; var d := b - a; var l := d.length(); global_position = a; n = maxi(2, roundi(l / 0.5))
	var c := CollisionShape3D.new(); c.shape = Mecanisme.boite(Vector3(1.6, 0.16, l)); var base := Basis.looking_at(-d.normalized()); c.transform = Transform3D(base, d / 2.0 - base.y * 0.08); add_child(c)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Modele.maillage("maille"); mm.instance_count = n
	for i in n: var k := (i + 0.5) / n; mm.set_instance_transform(i, Transform3D(base.scaled_local(Vector3(1, 1, l / n / 0.5)), d * k + Vector3.DOWN * sin(k * PI) * 0.05))
	planches = MultiMeshInstance3D.new(); planches.multimesh = mm; planches.material_override = Modele.mat(0.0, 0.0, 0.016); add_child(planches)
	if copie: planches.set_instance_shader_parameter("empreinte", 1.0); mm.visible_instance_count = 0; add_to_group("ponts")
	set_process(copie)
	if copie and m.lave: for i in 9: if m.brulant(a.lerp(b, (i + 0.5) / 9.0)): allumer(0.5); break
	set_physics_process(copie and m.lave)
func allumer(delai := 0.0, par_b := false) -> void: # la flamme court a cinq metres par seconde, puis chauffe encore un peu au bout
	if feu: return
	collision_layer = 0; bout = par_b; meche = -delai; feu = Modele.creer("languefeu"); feu.get_node("socle").visible = false; feu.get_node("suie").visible = false; add_child(feu); feu.global_position = b if bout else a; m.astuce("meche", "La liane brûle d'un bout à l'autre ! Une vraie mèche.")
func _physics_process(dt: float) -> void:
	if mort: return
	if feu == null:
		for f in get_tree().get_nodes_in_group("chaud"): if f.global_position.distance_to(a) < 1.2 or f.global_position.distance_to(b) < 1.2: allumer(0.0, f.global_position.distance_to(b) < f.global_position.distance_to(a)); break
		return
	var d := a.distance_to(b); var x := meche * 5.0; meche += dt; if x < 0.0: return
	if not feu.is_in_group("chaud"): feu.add_to_group("chaud"); Sons.jouer("meche", feu.global_position, 0.7, 1.4)
	var k := minf(1.0, meche * 5.0 / d); feu.global_position = (b if bout else a).lerp(a if bout else b, k) + Vector3.UP * 0.1; feu.scale = Vector3.ONE * (1.0 + 0.15 * sin(t * 30.0 + meche * 40.0)); var mm := planches.multimesh; if not bout: for i in mini(n, int(k * n)): mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))
	if k >= 1.0: for o in get_tree().get_nodes_in_group("piments"): if o.copie and not o.mort and o.meche <= 0.0 and o.fin < 0.0 and o.global_position.distance_to(feu.global_position) < 3.4: o.allumer()   # au bout, la meche crache plus loin
	if meche > d / 5.0 + 0.6: m.heros.copies.erase(self); effacer()
func _process(dt: float) -> void: # il se deroule d'une rive a l'autre
	t += dt; planches.multimesh.visible_instance_count = mini(n, int(t * 45.0) + 1); if t * 45.0 > n: set_process(false)
func plus_pres(p: Vector3) -> Vector3: return Geometry3D.get_closest_point_to_segment(p, a, b)
func effacer() -> void:
	if mort: return
	mort = true; collision_layer = 0; for g in get_groups(): remove_from_group(g)
	for i in 4: m.eclaboussure(a.lerp(b, (i + 0.5) / 4.0) + Vector3.UP * 0.2, Color("#ff6a20"), 7)
	queue_free()
