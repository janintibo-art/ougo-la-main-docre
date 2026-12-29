class_name MecaArchipel extends MecaDesert
# Les choses de l'Archipel des Coquilles : les courants.
const COQUES := ["flot"]
var flots: Array[MeshInstance3D] = []; var debit := 1.0
func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0)
	match g:
		"flot": _flot()
func _flot() -> void: # pts : le trajet, l : demi-largeur, v : vitesse, bas : au fond, sinon a la surface, si : le fait qui l'arrete
	position = Vector3.ZERO; rotation = Vector3.ZERO; add_to_group("flots"); debit = 0.0 if d.has("si") and Etat.fait(d.si) else 1.0
	var mt := ShaderMaterial.new(); mt.shader = preload("res://shaders/flot.gdshader"); mt.set_shader_parameter("vite", float(d.v) * 1.3); mt.set_shader_parameter("fond", 0.03 if d.get("bas", false) else 0.16)
	for y: float in ([0.35, 1.2, 2.2] if d.get("bas", false) else [0.0]):
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var long := 0.0; var pts: Array = d.pts; var n := 0
		for i in pts.size():
			var a: Vector2 = pts[maxi(i - 1, 0)]; var b: Vector2 = pts[mini(i + 1, pts.size() - 1)]; if pts[0] == pts[-1] and i in [0, pts.size() - 1]: a = pts[-2]; b = pts[1]
			var u := (b - a).normalized(); var c := Vector2(-u.y, u.x); if i > 0: long += pts[i].distance_to(pts[i - 1])
			for k: float in [-1.0, 1.0]:
				var q: Vector2 = pts[i] + c * k * float(d.l); st.set_uv(Vector2(long + y * 5.0, k)); st.add_vertex(Vector3(q.x, (m.hauteur(q.x, q.y) if d.get("bas", false) else m.eau + 0.05) + y, q.y))
			if i > 0: for k in [n - 2, n - 1, n, n, n - 1, n + 1]: st.add_index(k)
			n += 2
		var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = mt; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_instance_shader_parameter("force", debit); add_child(mi); flots.append(mi)
func pousse_en(p: Vector3) -> Vector3: # ce que ce courant donne ici
	if debit < 0.5 or (p.y < m.eau - 1.6) != bool(d.get("bas", false)): return Vector3.ZERO
	var ici := Vector2(p.x, p.z); var mieux := Vector3.ZERO; var pres: float = d.l; var pts: Array = d.pts
	for i in pts.size() - 1:
		var e := ici.distance_to(Geometry2D.get_closest_point_to_segment(ici, pts[i], pts[i + 1])); if e < pres: pres = e; var u: Vector2 = (pts[i + 1] - pts[i]).normalized(); mieux = Vector3(u.x, 0, u.y) * float(d.v) * (1.0 - smoothstep(0.75, 1.0, e / float(d.l)))
	return mieux
func _physics_process(dt: float) -> void:
	t += dt
	if g == "flot" and d.has("si"):
		var but := 0.0 if Etat.fait(d.si) else 1.0; if debit != but: debit = move_toward(debit, but, dt); for f in flots: f.set_instance_shader_parameter("force", debit)
