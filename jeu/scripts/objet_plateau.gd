class_name ObjetPlateau extends Objet
# Le menhir : tres lourd, un pas a chaque coup de tonnerre. La pierre d'orage : elle garde l'eclair. Le galet-miroir : il le tourne.
const MENHIRS := ["marcheur", "porteur"]; const PAS := 1.5; const GARDE := 14.0
var eveil := -1; var dort_ := -1   # eveil : -1 toujours debout, sinon le nombre de pas avant de se rendormir
var portee := 2.1; var vire := 0.0; var a_virer := 0; var  pas_a_faire := false; var marche := 0.0; var charge_ := 0.0; var fait_ := 0; var cap_ := 0.0; var pied := Vector3.ZERO; var recul := 0.0
func _ready() -> void:
	if id in MENHIRS: rotation.y = snappedf(rotation.y, PI / 4.0)
	if id == "miroir": rotation.y = snappedf(rotation.y, PI / 4.0)   # huit directions, pour viser juste
	super()
	Tonnerre.de(m)
	if id == "porteur": Modele.param(corps, "vif", 1.0)
	if id in MENHIRS: add_to_group("menhirs"); add_to_group("interactif"); remove_from_group("liable")
	if id == "orage": add_to_group("orages"); _briller()
func invite() -> String: return "Un quart de tour !" if id in MENHIRS and not mort else ""
func agir(_h: Heros) -> void: a_virer += 1; Sons.jouer("dalle", global_position, 0.8)   # il finit son pas, puis il tourne a droite
func poids() -> int: return 3 if id in MENHIRS else 1
func renvoi(a: Vector3) -> Vector3: # vu par celui qui l'a peint, ce qui arrive de dos repart a droite
	var f := global_basis.z; var d := f.cross(Vector3.UP); var n := (d - f).normalized(); var r := a - n * 2.0 * a.dot(n); return Vector3.ZERO if absf(a.dot(n)) < 0.2 else Vector3(r.x, 0, r.z).normalized()
func foudre() -> void:
	if id == "orage": remplir(GARDE)
	elif id == "porteur" and eveil >= 0: eveil = 3
func rappeler(p: Vector3, a: float) -> void: global_position = p; rotation.y = a; velocity = Vector3.ZERO; marche = 0.0; recul = 0.0; vire = 0.0; a_virer = 0; pas_a_faire = false; eveil = mini(eveil, 0); corps.position.y = 0.0; corps.rotation.z = 0.0; reset_physics_interpolation()
func _paupieres() -> void: # il se rendort debout
	for o in get_tree().get_nodes_in_group("orages"): if o.m == m and o.pleine() and eveil >= 0 and o.global_position.distance_to(global_position) < 2.4: eveil = maxi(eveil, 1)
	var v := int(eveil == 0); if v == dort_: return
	dort_ = v; corps.get_node("dort").visible = v == 1; corps.get_node("veille").visible = v == 0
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
		for o in get_tree().get_nodes_in_group("orages"): if o != self and o.m == m and o.charge_ < charge_ - 1.0 and o.global_position.distance_to(global_position) < 2.6: o.remplir(charge_ - 0.5)   # elle se partage, un peu moins forte a chaque pierre
	if id == "porteur": _paupieres()
	if id in MENHIRS and _marcher(dt): return
	super(dt)
func _marcher(dt: float) -> bool:
	if (is_instance_valid(bulle) and bulle) or leger() or not is_on_floor(): pas_a_faire = false; marche = 0.0; corps.rotation.z = 0.0; return false
	if pas_a_faire:
		pas_a_faire = false; if vire > 0.0 or a_virer > 0 or eveil == 0: return false
		if eveil > 0: eveil -= 1
		var a := global_basis.z
		if _libre(a): marche = 0.6; pied = global_position; fait_ += 1
		else: corps.rotation.z = 0.0; Sons.jouer("non", global_position, 0.5)
	if recul > 0.0: # quelqu'un s'est mis en travers : il revient ou il etait, sans se fâcher
		recul -= dt; var r := pied - global_position; velocity = Vector3(r.x, 0, r.z) * 9.0 + Vector3.DOWN * 2.0; move_and_slide(); if recul <= 0.0: velocity = Vector3.ZERO
		return true
	if marche <= 0.0:
		if vire <= 0.0 and a_virer > 0: a_virer -= 1; vire = 0.3; cap_ = snappedf(rotation.y - PI / 2.0, PI / 4.0)
		if vire > 0.0:
			vire -= dt; rotation.y = lerp_angle(rotation.y, cap_, clampf(dt * 14.0, 0.0, 1.0)); if vire <= 0.0: vire = 0.0; rotation.y = cap_
		return false
	marche -= dt; var k := clampf(1.0 - marche / 0.6, 0.0, 1.0); var v := ((pied + global_basis.z * PAS * k - global_position) / dt).limit_length(4.0); velocity = Vector3(v.x, -2.0, v.z); move_and_slide()
	corps.rotation.z = sin(k * PI) * 0.09 * (1.0 if fait_ % 2 == 0 else -1.0); corps.position.y = sin(k * PI) * 0.10
	if marche <= 0.0 and Vector2(global_position.x - pied.x, global_position.z - pied.z).distance_to(Vector2(global_basis.z.x, global_basis.z.z) * PAS) > 0.12: recul = 0.5; fait_ -= 1
	if marche <= 0.0: marche = 0.0; velocity = Vector3.ZERO; corps.rotation.z = 0.0; corps.position.y = 0.0; Sons.jouer("menhir_pas", global_position); m.poussiere(global_position); if global_position.distance_to(m.heros.global_position) < 7.0: m.secousse(0.12)
	return true
func _libre(a: Vector3) -> bool: # un mur, une chose, Ougo ou un trou : il attend poliment le coup suivant
	var ici := global_transform.translated(Vector3.UP * 0.32); var k := KinematicCollision3D.new()
	for i in 3: # une haie ne l'arrete pas : il passe au travers
		if not test_move(ici, a * PAS, k): break
		var o: Object = k.get_collider(); if o is Node and o.get_parent() is MecaPlateau and o.get_parent().g == "haie" and not o.get_parent().fini: o.get_parent().coucher(); continue
		return false
	var q := global_position + a * PAS; var bas: float = m.hauteur(q.x, q.z)
	return (bas > global_position.y - 1.3 and bas < global_position.y + 0.9) or m.sommet(q, global_position.y + 0.9, global_position.y - 1.3) > -50.0   # le relief d'abord : un rayon tombe parfois pile entre deux triangles
