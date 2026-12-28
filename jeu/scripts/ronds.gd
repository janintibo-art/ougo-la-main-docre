class_name Ronds extends MultiMeshInstance3D
# Le bord net d'une voix, dessine au sol : des tirets turquoise, et un rond de grains qui court du chanteur jusqu'au bord. Meme outil pour la limite de sa peur.
var m; var rayon := 3.0; var tirets := 26; var court := 10; var t := 0.0; var pose := Vector3.INF; var hs: PackedFloat32Array = []
static var trait_m: BoxMesh
static func creer(monde: Node3D, r: float, c: Color, qui_court := true) -> Ronds:
	if trait_m == null: trait_m = BoxMesh.new(); trait_m.size = Vector3(0.46, 0.035, 0.11)
	var o := Ronds.new(); o.m = monde; o.rayon = r; o.tirets = roundi(r * 8.0); o.court = 12 if qui_court else 0; o.top_level = true; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = trait_m; mm.instance_count = o.tirets + o.court; o.multimesh = mm; o.material_override = BulleBlanche.uni(c); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-r - 1.0, -4.0, -r - 1.0), Vector3(r * 2.0 + 2.0, 8.0, r * 2.0 + 2.0)); o.visible = false; return o
func montrer(p: Vector3, oui: bool, dt: float) -> void:
	visible = oui; if not oui: return
	t += dt
	if pose.distance_to(p) > 0.08: # il suit le relief
		pose = p; global_transform = Transform3D(Basis.IDENTITY, p); hs.resize(tirets)
		for i in tirets: var a := i * TAU / tirets; var q := Vector3(sin(a), 0, cos(a)) * rayon; hs[i] = _sol(p + q) - p.y + 0.05; multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a), Vector3(q.x, hs[i], q.z)))
	var k := fposmod(t, 1.0)
	for i in court: var a := i * TAU / court + 0.3; var r := rayon * k; multimesh.set_instance_transform(tirets + i, Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (0.25 + 0.75 * sin(k * PI))), Vector3(sin(a) * r, lerpf(0.05, hs[int(i * tirets / float(court))], k), cos(a) * r)))
func _sol(p: Vector3) -> float: var y: float = m.sommet(p, p.y + 1.6, p.y - 1.6); return y if y > -50.0 else m.hauteur(p.x, p.z)
