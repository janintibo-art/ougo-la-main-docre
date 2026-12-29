class_name ObjetFalaises extends Objet
# L'eventail qui souffle, le nuage qui porte un ami, l'oeuf-ballon qui rend leger ; et le gros galet qui boude.
const OCRE := Color("#ff8a2a"); const PAYS := Color("#4fd8d0")
var ruban: Ruban; var hote: Node3D; var seul := 0.0; var vide := 0.0; var dort_t := 0.0; var retour := false; var ferme := 0.0; var part := false; var envol := false; var bouchon := ""; var gonfle := 0.0; var amis: Array = []
func _ready() -> void:
	super(); for n in corps.get_children(): n.set_meta("p", n.position)
	match id:
		"eventail": ruban = Ruban.creer(m, self, OCRE); add_child(ruban); add_to_group("souffleurs")
		"nuagedodu": add_to_group("nuages"); collision_layer = 4; collision_mask = 0; corps.get_node("paupieres").visible = false
		"oeufballon": add_to_group("oeufs"); collision_layer = 0; collision_mask = 0; position.y += 0.0 if hote else 0.25
		"galetboudeur": remove_from_group("liable"); _tete("boude")
func _tete(n: String) -> void: for q in ["boude", "sourit", "dort"]: corps.get_node(q).visible = q == n
func mou() -> bool: return id == "nuagedodu" or super()
func _physics_process(dt: float) -> void:
	if mort: return
	match id:
		"eventail": _souffler(dt); super(dt)
		"nuagedodu": t += dt; _nuage(dt)
		"oeufballon": t += dt; _oeuf(dt)
		"galetboudeur":
			if envol:
				velocity = Vector3.ZERO; global_position.y += dt * 4.0; corps.rotation.z = sin(t * 5.0) * 0.2; t += dt; if global_position.y > depart.y + 26.0: queue_free()
			else: super(dt)
# ------------------------------------------------------------ l'Eventine
func _souffler(_dt: float) -> void:
	ruban.vif = not (is_instance_valid(porteur) and porteur) and enfoui <= 0.0
	corps.get_node("roue").rotation.y = sin(t * 9.0) * 0.45; corps.get_node("joues").scale = Vector3.ONE * (1.12 + sin(t * 5.0) * 0.10); corps.get_node("piedG").position.y = corps.get_node("piedG").get_meta("p").y + maxf(0.0, sin(t * 4.0)) * 0.03; corps.get_node("piedD").position.y = corps.get_node("piedD").get_meta("p").y + maxf(0.0, -sin(t * 4.0)) * 0.03
	if fmod(t, 2.0) < _dt: Sons.jouer("ruban", global_position, 0.5)
# ------------------------------------------------------------ le nuage : il porte un ami, et s'ennuie tout seul
func _dessus_n(p: Vector3) -> bool: var v := p - global_position; return v.y > 0.2 and v.y < 1.0 and Vector2(v.x, v.z).length() < 1.25
func passagers() -> Array:
	var l: Array = []; var h: Heros = m.heros; if h.au_sol and h.monture == null and _dessus_n(h.global_position): l.append(h)
	for o in m.get_children(): if o != self and ((o is Objet and not o.mort and o.id not in ["luciole", "ptero", "oeufballon", "chouette", "nuagedodu"]) or (o is Bete and not o.mort)) and _dessus_n(o.global_position): l.append(o)
	return l
func _nuage(dt: float) -> void:
	var h: Heros = m.heros; var l := passagers(); var ougo: bool = h in l; var p0 := global_position; var dep := Vector3.ZERO
	attente = attente + dt if not l.is_empty() else 0.0; vide = 0.0 if not l.is_empty() else vide + dt; if ougo: h.sur_nuage = 0.15
	if l.any(func(o: Node3D) -> bool: return Vent.lourd(o) and o.is_in_group("poids")): # trop lourd : il descend, « plop »
		seul += dt; dep.y = -dt; if seul > 1.6: m.astuce("nuagelourd", "Trop lourd pour un nuage ! Il ne porte que ce qui est léger."); if copie: _plop()
	else: seul = 0.0
	if m.brulant(global_position) and global_position.y < m.eau + 1.0 and copie: Sons.jouer("gresille", global_position); m.astuce("pschitt", "Pschitt ! Le nuage s'est évaporé."); m.heros.copies.erase(self); effacer(); return
	var r := Vent.trouve(m, global_position + Vector3.UP * 0.3, 1.5) if seul == 0.0 else null; var va := r != null and attente > 0.3 and not (ougo and h.bloque)
	if va: var but := r.mene(global_position, 0.2, 0.5) - global_position; if ougo and but.length() > 0.001 and _filet(h.global_position, but.normalized()): va = false
	if va and not part and vit < 0.1: part = true; Sons.jouer("nuage_part", global_position, 0.7)
	if not va: part = false
	vit = move_toward(vit, Ruban.VITE if va else 0.0, 7.0 * dt)
	if va:
		dep = r.mene(global_position, vit * dt, 0.5) - global_position; if dep.length() < 0.0004: vit = 0.0
	elif retour and vide > 3.0 and seul == 0.0 and global_position.distance_to(depart) > 0.01: vit = minf(vit + 9.0 * dt, 4.0); dep = global_position.move_toward(depart, vit * dt) - global_position
	elif retour and vide > 3.0: vit = 0.0
	global_position = p0 + dep
	for c in amis: if is_instance_valid(c) and not c in l: c.platform_floor_layers = 0xFFFFFFFF
	amis = l.filter(func(o: Node3D) -> bool: return o != h); for c in amis: c.platform_floor_layers = 0   # c'est le nuage qui le deplace, le sol ne doit pas le pousser en plus
	for c in amis: if dep != Vector3.ZERO: c.global_position += dep; if c is Objet: c.velocity = Vector3.ZERO
	if ougo and dep.length() > 0.5 * dt: h.porte = 0.2
	ferme = move_toward(ferme, 1.0 if l.is_empty() and vide > 2.5 else 0.0, dt * 4.0); corps.get_node("paupieres").visible = ferme > 0.5; corps.get_node("visage").visible = ferme <= 0.5
	var b := 0.035 * sin(t * 1.7) + (0.10 if not l.is_empty() else 0.0); corps.scale = Vector3(1.0 + b * 0.5, 1.0 - b * 0.8, 1.0 + b * 0.5) if t > 0.5 else corps.scale
	if global_position.y < m.eau - 0.4 and copie: _plop()
func _plop() -> void: Sons.jouer("oeuf_pop", global_position, 0.7); m.heros.copies.erase(self); effacer()
func _filet(p: Vector3, a: Vector3) -> bool: # Ougo est a bord : les colle-doigts l'arretent
	var w := get_world_3d().direct_space_state
	for y: float in [0.3, 1.1]: for s: float in [-0.35, 0.0, 0.35]: var o := p + Vector3.UP * y + a.cross(Vector3.UP) * s; if not w.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + a * 0.6, 16)).is_empty(): return true
	return false
# ------------------------------------------------------------ l'oeuf-ballon
static func proche_lourd(mo: Node3D, p: Vector3, r := 1.6) -> Node3D: # a quoi il va se nouer
	var mieux: Node3D = null; var e := r
	for o in mo.get_tree().get_nodes_in_group("poids") + mo.get_tree().get_nodes_in_group("accroches"):
		if o is Bete or (o is Objet and (not Vent.lourd(o) or o == mo.heros.monture)): continue
		var v: Vector3 = o.global_position - p; var d := maxf(0.0, Vector2(v.x, v.z).length() - (0.6 if o is Objet and o.id in ["galetboudeur", "boulet"] else 0.0)); if d < e and v.y < 1.4 and v.y > -3.0: e = d; mieux = o
	return mieux
func nouer(o: Node3D) -> void:
	hote = o; if is_instance_valid(lie) and lie: lie.lacher()
	remove_from_group("liable"); if t > 0.0: Sons.jouer("oeuf_noeud", global_position)
	if o is Objet:
		o.alleger(self); if o is ObjetFalaises and o.id == "galetboudeur": o._leger_enfin()
	elif o.has_method("noue"): o.noue(self)
func _leger_enfin() -> void: # le galet boudeur ne l'est plus
	_tete("sourit"); if t > 0.5: Sons.jouer("galet_oh", global_position)
	if bouchon != "" and not envol: envol = true; Etat.faire(bouchon); remove_from_group("poids"); remove_from_group("liable"); collision_layer = 0; Sons.jouer("resolu", global_position); m.jeu.garder()
func _oeuf(dt: float) -> void:
	gonfle = move_toward(gonfle, 1.0, dt * 3.0); corps.get_node("joues").scale = Vector3.ONE * (1.0 + 0.18 * sin(t * 4.0)); corps.get_node("bebe").rotation.y = sin(t * 1.1) * 0.5; corps.get_node("ficelle").visible = hote != null
	if hote != null:
		if not is_instance_valid(hote) or (hote is Objet and hote.mort):
			hote = null; if copie: eclater(false); return
		else: global_position = hote.global_position + Vector3.UP * (hauteur_de(hote) + 0.45 + sin(t * 2.0) * 0.05); return
	var p0 := global_position
	if is_instance_valid(lie) and lie and not lie.inverse: global_position = global_position.move_toward(lie.global_position + lie.ecart, 8.0 * dt)
	else:
		var r := Vent.trouve(m, global_position, 1.4)
		if r: # leger : il voyage, et se noue a ce qui fait monter le vent
			vit = move_toward(vit, Ruban.VITE, 8.0 * dt); global_position = r.mene(global_position, vit * dt, -0.6)
			if r.bute and r.quoi and is_instance_valid(r.quoi) and (global_position - r.pied).dot(r.dir) > r.axe - 0.35: nouer(r.quoi); return
		else:
			vit = 0.0; var sol: float = m.sommet(global_position, global_position.y + 0.3, global_position.y - 9.0); if sol < -50.0: sol = m.eau
			global_position.y = move_toward(global_position.y, maxf(sol, m.eau) + 0.8 + sin(t * 2.0) * 0.06, dt)
	if t > 0.35 or p0.distance_to(global_position) > 0.001: var o := proche_lourd(m, global_position, 1.3); if o: nouer(o)
	corps.rotation.z = sin(t * 2.6) * 0.12
	if m.brulant(global_position) and copie: Sons.jouer("oeuf_pop", global_position); m.heros.copies.erase(self); effacer()
static func hauteur_de(o: Node3D) -> float: return o.dessus_ballon() if o.has_method("dessus_ballon") else (2.6 if o.id == "galetboudeur" else (2.0 if o.id == "boulet" else float(ObjetVolcan.DESSUS.get(o.id, 1.2)))) if o is Objet else 1.5
func eclater(rire := true) -> void: # un chardon, ou la fin du voyage
	if mort: return
	if rire: Sons.jouer("oeuf_pop", global_position)
	m.heros.copies.erase(self); effacer()
func effacer() -> void:
	var o := hote; hote = null; super()
	for c in amis: if is_instance_valid(c): c.platform_floor_layers = 0xFFFFFFFF
	if id == "oeufballon" and is_instance_valid(o) and o: if o is Objet: o.alourdir(); if o is ObjetFalaises and o.id == "galetboudeur" and not o.envol: o._tete("dort" if o.timbre else "boude")
	if id == "oeufballon" and is_instance_valid(o) and o and not o is Objet and o.has_method("denoue"): o.denoue()
