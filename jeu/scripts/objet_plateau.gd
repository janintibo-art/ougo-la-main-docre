class_name ObjetPlateau extends Objet
# Le menhir : tres lourd, un pas a chaque coup de tonnerre. La pierre d'orage : elle garde l'eclair. Le galet-miroir : il le tourne.
const PAS := 1.5; const GARDE := 10.0
var pas_a_faire := false; var marche := 0.0; var charge_ := 0.0; var fait_ := 0
func _ready() -> void:
	if id == "miroir": rotation.y = snappedf(rotation.y, PI / 4.0)   # huit directions, pour viser juste
	super()
	Tonnerre.de(m)
	if id == "marcheur": add_to_group("menhirs"); remove_from_group("liable")
	if id == "orage": add_to_group("orages"); _briller()
func poids() -> int: return 3 if id == "marcheur" else 1
func renvoi(a: Vector3) -> Vector3: # vu par celui qui l'a peint, ce qui arrive de dos repart a droite
	var f := global_basis.z; var d := f.cross(Vector3.UP); var n := (d - f).normalized(); var r := a - n * 2.0 * a.dot(n); return Vector3.ZERO if absf(a.dot(n)) < 0.2 else Vector3(r.x, 0, r.z).normalized()
func foudre() -> void: if id == "orage": remplir(GARDE)
func remplir(c: float) -> void:
	if c <= charge_: return
	if charge_ <= 0.0: Sons.jouer("orage_plein", global_position)
	charge_ = c; _briller()
func pleine() -> bool: return charge_ > 0.0 and not mort
func _briller() -> void: Modele.param(corps, "allume", 0.9 * smoothstep(0.0, GARDE, charge_) + (0.35 if charge_ > 0.0 else 0.0))
func _physics_process(dt: float) -> void:
	if mort: return
	if id == "orage" and charge_ > 0.0:
		charge_ = maxf(0.0, charge_ - dt); _briller()
		for o in get_tree().get_nodes_in_group("orages"): if o != self and o.m == m and o.charge_ < charge_ - 2.0 and o.global_position.distance_to(global_position) < 2.3: o.remplir(charge_ - 1.0)   # elle se partage, un peu moins forte a chaque pierre
	if id == "marcheur" and _marcher(dt): return
	super(dt)
func _marcher(dt: float) -> bool:
	if (is_instance_valid(bulle) and bulle) or leger() or not is_on_floor(): pas_a_faire = false; marche = 0.0; corps.rotation.z = 0.0; return false
	if pas_a_faire:
		pas_a_faire = false; var a := global_basis.z
		if _libre(a): marche = 0.6; fait_ += 1
		else: corps.rotation.z = 0.0; Sons.jouer("non", global_position, 0.5)
	if marche <= 0.0: return false
	marche -= dt; var k := clampf(1.0 - marche / 0.6, 0.0, 1.0); var v := global_basis.z * PAS / 0.6; velocity = Vector3(v.x, -2.0, v.z); move_and_slide()
	corps.rotation.z = sin(k * PI) * 0.09 * (1.0 if fait_ % 2 == 0 else -1.0); corps.position.y = sin(k * PI) * 0.10
	if marche <= 0.0: marche = 0.0; velocity = Vector3.ZERO; corps.rotation.z = 0.0; corps.position.y = 0.0; Sons.jouer("menhir_pas", global_position); m.poussiere(global_position); if global_position.distance_to(m.heros.global_position) < 7.0: m.secousse(0.12)
	return true
func _libre(a: Vector3) -> bool: # un mur, une chose, Ougo ou un trou : il attend poliment le coup suivant
	var ici := global_transform.translated(Vector3.UP * 0.32); if test_move(ici, a * PAS): return false
	var q := global_position + a * PAS; return m.sommet(q, global_position.y + 0.9, global_position.y - 1.3) > -50.0
