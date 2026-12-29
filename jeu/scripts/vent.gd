class_name Vent
# Le vent des Falaises : un seul calcul par pas de physique, avant tous les objets. « Le vent emporte ce qui est leger. Ce qui est lourd le fait monter. »
const PASSE := ["piment", "geyser"]   # ranges avec les choses qui pesent, mais le vent leur passe a cote
static func passe(m: Node3D, _dt: float) -> void:
	for r in m.get_tree().get_nodes_in_group("rubans"): r.tracer()
static func lourd(o: Node3D) -> bool: return o is Objet and not o.mort and o.id not in PASSE and not o.leger() and not (is_instance_valid(o.porteur) and o.porteur)
static func trouve(m: Node3D, p: Vector3, demi := Ruban.DEMI, sauf: Node3D = null) -> Ruban: # le souffle qui passe ici ; une montee gagne toujours sur un ruban a plat
	var mieux: Ruban = null; var note := 1e9
	for r: Ruban in m.get_tree().get_nodes_in_group("rubans"):
		if not r.vif or r.source == sauf: continue
		var s := r.ou(p, demi); if s == 0: continue
		var k := (0.0 if r.vieux else 100.0) + (100.0 if s == 1 else 0.0) + p.distance_to(r.pied); if k < note: note = k; mieux = r
	return mieux
static func souffle_sur(m: Node3D, c: Vector3, rayon: float) -> Ruban: # le premier souffle qui touche cette boule
	for r: Ruban in m.get_tree().get_nodes_in_group("rubans"): if r.vif and r.touche(c, rayon): return r
	return null
static var tient: Node3D   # le Grand Vent qui le porte deja garde Ougo la ou deux routes se croisent
static func ailes(h: Heros, dt: float) -> bool: # Ougo tient ses plumes : le vent le porte
	if h.porte > 0.0 and is_instance_valid(tient) and tient and tient.is_inside_tree() and tient.emporte(h, dt): return true
	for g in h.get_tree().get_nodes_in_group("grandsvents"): if g.emporte(h, dt): tient = g; return true
	var r := trouve(h.m, h.global_position); if r == null: return false
	var v := h.global_position - r.pied; var s := v.dot(r.dir); var y := v.y; var d := Vector3(h.e.dir.x, 0, h.e.dir.y).limit_length(1.0) if not h.bloque else Vector3.ZERO; h.porte = 0.2
	var pousse := r.dir * Ruban.VITE; var haut := r.haut - 0.02
	if r.bute and s >= r.axe - r.large and s <= r.axe + r.fond() and y < haut - 0.25: pousse = (r.dir * (r.axe - s) - r.cote * v.dot(r.cote)).limit_length(1.0) * 1.2; h.velocity.y = minf(4.0, h.velocity.y + 26.0 * dt) if h.velocity.y < 4.0 else h.velocity.y
	elif r.bute and y > haut - 1.3: h.velocity.y = clampf((haut - y) * 8.0, -1.25, 4.0)
	else: h.velocity.y = maxf(h.velocity.y, 0.0)
	if h.velocity.y > 0.0 and r.bute: h.velocity.y = minf(h.velocity.y, maxf(0.0, (haut - y) / maxf(dt, 0.001)))
	h.velocity.x = move_toward(h.velocity.x, d.x * 5.0 + pousse.x, 30.0 * dt); h.velocity.z = move_toward(h.velocity.z, d.z * 5.0 + pousse.z, 30.0 * dt)
	return true
static func aimant(m: Node3D, p: Vector3, a: float) -> float: # la creature se tourne d'elle-meme vers une cible proche de la visee
	var mieux := a; var note := deg_to_rad(16.0)
	for c in m.get_tree().get_nodes_in_group("cibles_vent"):
		if c.prise(): continue
		var q: Vector3 = c.cible(); var v := Vector2(q.x - p.x, q.z - p.z); var l := v.length(); if l < 1.0 or l > 14.0 or q.y < p.y - 1.5 or q.y > p.y + 9.0: continue
		var e := absf(angle_difference(a, atan2(v.x, v.y))); if e < note and l * sin(e) < 3.2: note = e; mieux = atan2(v.x, v.y)
	return mieux
