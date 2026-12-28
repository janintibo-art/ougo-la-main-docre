class_name Boum extends Node3D
# L'explosion d'un piment : un anneau de nuages ronds, sans eclair. Elle casse les bouchons et les murs fissures, brule les ronces, allume les vasques, fait eclater les betes.
const OUGO := 2.2; const CHAINE := 3.2
var t := 0.0; var taille := 1.0; var n: Array[MeshInstance3D] = []
static func image(m: Node3D, p: Vector3, e: float) -> Boum: # le dessin et le bruit seuls
	var b := Boum.new(); b.taille = e; m.add_child(b); b.global_position = p; Sons.jouer("boum", p, e, 2.0 - e); m.eclaboussure(p, Color("#ffd36a"), 12); return b
static func eclater(m: Node3D, p: Vector3) -> void:
	var b := image(m, p, 1.0); m.secousse(0.35)
	for x in b.get_tree().get_nodes_in_group("boumables"): if is_instance_valid(x) and x.loin(p) <= ObjetVolcan.RAYON: x.sauter()
	for x in b.get_tree().get_nodes_in_group("fissures"): if ecart(x, p, 2.2, 0.6) <= ObjetVolcan.RAYON: x.casser()
	for x in b.get_tree().get_nodes_in_group("brulables"): if ecart(x, p, 2.2 if x.g == "ronces" else 0.4, 0.4) <= ObjetVolcan.RAYON: x.bruler()
	for x in b.get_tree().get_nodes_in_group("ennemis"): if x.global_position.distance_to(p) < ObjetVolcan.RAYON: x.toucher(9, p)
	for x in b.get_tree().get_nodes_in_group("piments"): if not x.mort and x.fin < 0.0 and x.global_position.distance_to(p) < CHAINE: x.fin = 0.25
	var h: Heros = m.heros; var c := h.global_position + Vector3.UP * 0.65
	if c.distance_to(p) < OUGO and b.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p, c, 1 | 4)).is_empty(): var sur_tortue: bool = b.get_tree().get_nodes_in_group("tortues").any(func(x: ObjetVolcan) -> bool: return x.dessus(h.global_position)); h.blesser(1, Vector3.ZERO if sur_tortue else p); m.astuce("recule", "Un piment qui gonfle va faire boum. Recule de trois pas !")
static func ecart(x: Node3D, p: Vector3, lx: float, lz: float) -> float: # distance au plus pres d'un mur dresse
	var r: Vector3 = (p - x.global_position).rotated(Vector3.UP, -x.rotation.y); return Vector3(maxf(absf(r.x) - lx, 0.0), maxf(-r.y, 0.0), maxf(absf(r.z) - lz, 0.0)).length()
func _ready() -> void:
	scale = Vector3.ONE * taille
	if Vapeur.forme == null: Vapeur.forme = Modele.maillage("nuage")
	for i in 16: var o := MeshInstance3D.new(); o.mesh = Vapeur.forme; o.material_override = Modele.mat(0.0, 0.25, 0.02); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.set_instance_shader_parameter("couleur", [Color("#ffffff"), Color("#ff9a7a"), Color("#ffd98a")][i % 3]); add_child(o); n.append(o)
	_process(0.0)
func _process(dt: float) -> void:
	t += dt; var k := clampf(t / 0.35, 0.0, 1.0); var f := clampf((t - 0.30) / 0.45, 0.0, 1.0); var e := 1.0 - pow(1.0 - k, 3.0)
	for i in n.size(): var a := i * 2.399; var b := 0.25 + 0.75 * fmod(i * 0.618, 1.0); n[i].position = Vector3(cos(a) * b, 0.15 + (1.0 - b) * 1.1, sin(a) * b) * e * 2.1 + Vector3.UP * f * 0.5; n[i].scale = Vector3.ONE * (0.35 + 1.25 * e) * (1.0 - f) + Vector3.ONE * 0.001
	if t > 0.8: queue_free()
