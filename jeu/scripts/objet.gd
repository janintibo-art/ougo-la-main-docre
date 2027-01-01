class_name Objet extends CharacterBody3D
# Chose qu'on peut peindre, empiler, tirer a la liane : bloc, rondin, tambour, feu, champilampe, pteroplume, boulet.
var m; var id := ""; var copie := true; var lie: Heros = null; var tenu := false; var vol := false
var corps: Node3D; var info: Dictionary; var t := 0.0; var depart := Vector3.ZERO; var flamme: Node3D; var mort := false; var brule := 0.0
var bulle: Node3D; var agrippe := 0.0; var monte := 0.0; var haut := 0.0; var pousse := 0.0; var forme: CollisionShape3D; var ecorce: Mecanisme; var grimpe := 0.0   # graine qui pousse ; scarabee qui grimpe
var porteur: Node3D   # la chouette qui l'emporte
var lance := Vector3.ZERO; var attente := 0.0; var vit := 0.0; var cible: Node3D   # lance par une grenouille ; glisse du nenuphar
const LUMIERES := {"feu": ["#ff9a4a", 1.5, 7.0], "champilampe": ["#6ff5e0", 1.8, 9.0], "luciole": ["#f2ff9a", 1.9, 9.5]}
func _ready() -> void:
	collision_layer = 4; collision_mask = 1 | 4 | 2; safe_margin = 0.01; floor_max_angle = deg_to_rad(50); depart = global_position
	var c := CollisionShape3D.new()
	if id == "boulet": info = {"cout": 0}; var s := SphereShape3D.new(); s.radius = 1.12; c.shape = s
	elif id == "ancre": info = {"cout": 0, "boite": Vector3(1.3, 1.5, 0.8), "h": 0.75}; var s := BoxShape3D.new(); s.size = info.boite; c.shape = s; c.position.y = 0.75
	elif id == "bouchonblanc": info = {"cout": 0, "boite": Vector3(0.8, 0.7, 0.8), "h": 0.35}; var s := BoxShape3D.new(); s.size = info.boite; c.shape = s; c.position.y = 0.35
	elif id == "porteur": info = {"cout": 0, "boite": Vector3(1.4, 3.1, 1.3), "h": 1.57}; var s := BoxShape3D.new(); s.size = info.boite; c.shape = s; c.position.y = info.h
	elif id == "galetboudeur": info = {"cout": 0}; var s := CylinderShape3D.new(); s.radius = 1.2; s.height = 2.6; c.shape = s; c.position.y = 1.3
	else: info = Empreintes.TOUT[id]
	if id == "filant": var s := CylinderShape3D.new(); s.radius = 1.3; s.height = 0.24; c.shape = s
	elif id == "nuagedodu": var s := CylinderShape3D.new(); s.radius = 1.1; s.height = 0.5; c.shape = s; c.position.y = 0.25
	elif info.has("boite"): var s := BoxShape3D.new(); s.size = info.boite; c.shape = s; c.position.y = info.h
	var vole: bool = id in ["ptero", "luciole", "chouette"]
	if vole: var s := SphereShape3D.new(); s.radius = 0.2; c.shape = s; collision_layer = 0; collision_mask = 0
	add_child(c); forme = c; corps = Modele.creer(id); add_child(corps)
	if copie: Modele.param(corps, "empreinte", 1.0); Modele.pop(corps)
	if id == "filant": collision_mask |= 32   # il bute aussi sur les tiges des dormeurs
	if id == "rondin": collision_mask = 1   # les rondins glissent les uns contre les autres
	if (not vole or id == "chouette") and id != "nuagedodu": add_to_group("liable")
	if id == "chouette": add_to_group("vole")
	if id not in ["champilampe", "ptero", "feu", "luciole", "filant", "graine", "traineau", "chouette", "grillon", "os", "coquille", "eventail", "nuagedodu", "oeufballon"]: add_to_group("poids")
	if id == "scarabee": collision_mask = 1 | 4; for n in corps.get_children(): n.set_meta("p", n.position)
	if LUMIERES.has(id):
		add_to_group("lumiere"); var l := OmniLight3D.new(); l.position.y = 1.1 if id != "luciole" else 0.0; l.light_color = Color(LUMIERES[id][0]); l.light_energy = LUMIERES[id][1]; l.omni_range = LUMIERES[id][2]; l.omni_attenuation = 1.0; add_child(l); Modele.lampe(l, m); flamme = corps.get_node_or_null("flamme") if id == "feu" else null
	if id == "feu": add_to_group("chaud")
func _physics_process(dt: float) -> void:
	t += dt
	if flamme: flamme.scale = Vector3(1.0 + sin(t * 13.0) * 0.07, 1.0 + sin(t * 9.0) * 0.14, 1.0 + cos(t * 11.0) * 0.07); flamme.rotation.y = t * 1.4
	if id == "ptero":
		for n in corps.get_children(): if n.name.begins_with("aile"): n.rotation.z = (sin(t * (3.0 if vol else 9.0)) * (0.15 if vol else 0.5)) * (1.0 if n.name == "aileG" else -1.0)
		return
	if mort or (is_instance_valid(porteur) and porteur): return
	if enfoui > 0.0: _ramper(dt); return
	if leger(): _planer(dt); return
	if m.lave and _brule(dt): return
	if id == "feu" and m.lagon and global_position.y < m.eau - 0.4: Sons.jouer("gresille", global_position); m.eclaboussure(global_position + Vector3.UP * 0.5, Color("#e4fdff"), 14); m.astuce("feueau", "Pschit ! Sous l'eau, le feu s'éteint."); m.heros.copies.erase(self); effacer(); return
	if id == "luciole": _voleter(dt); return
	if id == "filant": _filer(dt); return
	agrippe = maxf(0.0, agrippe - dt); var flot: Vector3 = m.courant(global_position) if m.lagon and agrippe == 0.0 else Vector3.ZERO
	if m.lagon and is_instance_valid(bulle) and bulle and _en_bulle(dt, flot): return
	if id == "graine" and _pousser(dt): return
	if id == "scarabee" and _porter(dt): return
	if id == "grenouille": _ressort(dt)
	var eau: float = m.eau; var fond: float = m.hauteur(global_position.x, global_position.z); var flotte: bool = info.get("flotte", false) and not m.nues
	if is_instance_valid(lie) and lie and not lie.inverse:
		var but := lie.global_position + lie.ecart; var v := (but - global_position) * 11.0; velocity = v.limit_length(9.0)
		if id == "boulet": velocity.y = -4.0; var h := Vector3(velocity.x, 0, velocity.z); if h.length() > 0.2: corps.global_rotate(Vector3.UP.cross(h).normalized(), h.length() * dt / 1.12)
	elif lance != Vector3.ZERO: # en l'air, lance par une grenouille
		velocity.x = lance.x; velocity.z = lance.z; velocity.y -= Heros.G * dt
	else:
		if flot != Vector3.ZERO and is_in_group("poids") and not info.get("flotte", false): flot = Vector3.ZERO   # le lourd reste ou il est
		velocity.x = move_toward(velocity.x, flot.x, 30 * dt); velocity.z = move_toward(velocity.z, flot.z, 30 * dt); velocity.y = maxf(velocity.y - 22.0 * dt, -20.0)
	if flotte: # au-dessus de l'eau il se cale au niveau, meme si son bout touche la rive
		var tire: bool = is_instance_valid(lie) and lie != null; var nage := fond < eau - 0.25 and global_position.y < eau + (0.3 if m.lave else 0.6) and not (tire and global_position.y > eau)
		collision_mask = 0 if nage and not tire and flot == Vector3.ZERO else (1 if id != "os" else 5)
		if nage and m.lagon: global_position.y = move_toward(global_position.y, eau - float(info.get("cale", 0.42)) + sin(t * 1.5) * 0.015, 2.4 * dt); velocity.y = 0.0; lance = Vector3.ZERO
		elif nage: global_position.y = lerpf(global_position.y, eau - float(info.get("cale", 0.42)) + sin(t * 1.5) * 0.015, 0.2); velocity.y = 0.0; lance = Vector3.ZERO
	if velocity.length() > 0.02: move_and_slide()
	if fond > (eau + 0.3 if flotte else eau - 0.5) and global_position.y < fond - (0.7 if flotte else 0.35): _remonter()
	if lance != Vector3.ZERO and (is_on_floor() or is_on_wall()): lance = Vector3.ZERO; velocity = Vector3.ZERO; Sons.jouer("dalle", global_position, 0.7); m.poussiere(global_position)
	if global_position.y < eau - 1.3 and fond < eau - 0.5 and not flotte and not m.lagon:
		m.plouf(global_position)
		if copie: effacer()
		else: global_position = depart; velocity = Vector3.ZERO
func _en_bulle(dt: float, flot: Vector3) -> bool: # une bulle la tient : elle monte, puis elle flotte, le dos au sec
	var but: float = m.eau - (float(info.boite.y) - 0.35 if info.has("boite") else 0.8); if global_position.y > but + 0.4: return false
	monte = move_toward(monte, 1.4, dt * 1.5); velocity = Vector3(move_toward(velocity.x, flot.x, 6.0 * dt), clampf((but + sin(t * 1.5) * 0.03 - global_position.y) * 4.0, -1.0, monte), move_toward(velocity.z, flot.z, 6.0 * dt)); move_and_slide(); return true
var cuisson := 0.0
func _brule(dt: float) -> bool: # sur la lave, les plantes brulent et la glace fond : elles ne portent jamais Ougo
	var sort: String = Empreintes.LAVE.get(id, "coule")
	if sort not in ["brule", "fond"] or not m.brulant(global_position) or global_position.y > m.eau + 0.3: return false
	if cuisson == 0.0: collision_layer = 0; remove_from_group("poids"); remove_from_group("liable"); Sons.jouer("gresille", global_position); if is_instance_valid(lie) and lie: lie.lacher()
	cuisson += dt; var k := minf(1.0, cuisson / (0.3 if sort == "fond" else 0.6)); global_position.y -= dt * 0.7; Modele.param(corps, "couleur", Color.WHITE.lerp(Color(0.25, 0.12, 0.2), k)); corps.scale = Vector3(1.0, 1.0 - 0.6 * k, 1.0)
	if k >= 1.0: m.eclaboussure(Vector3(global_position.x, m.eau + 0.2, global_position.z), Color("#7fd4ff") if sort == "fond" else m.goutte, 12); m.heros.copies.erase(self); effacer()
	return true
# ------------------------------------------------------------ leger : un oeuf-ballon le tient. Il ne pese plus nulle part, le vent l'emporte, la liane le tire comme une plume
var ballon: Node3D; var timbre := false; var voyage := 0.0; var pesait := false; var tirable := true
func leger() -> bool: return is_instance_valid(ballon) and ballon != null and not ballon.mort
func alleger(b: Node3D) -> void: ballon = b; collision_mask = 1 if id == "rondin" else collision_mask; floor_snap_length = 0.0; vit = 0.0; lance = Vector3.ZERO; velocity = Vector3.ZERO; voyage = 0.0; pesait = is_in_group("poids"); tirable = is_in_group("liable"); if pesait: remove_from_group("poids"); add_to_group("legeres"); if not tirable: add_to_group("liable"); if copie or id == "galetboudeur": Modele.param(corps, "pale", 0.45)
func alourdir() -> void:
	floor_snap_length = 0.1
	ballon = null; vit = 0.0; velocity = Vector3.ZERO; corps.position.y = 0.0; corps.rotation.z = 0.0; Modele.param(corps, "pale", 0.0); if mort: return
	remove_from_group("legeres"); if pesait: add_to_group("poids")
	if not tirable: remove_from_group("liable"); if is_instance_valid(lie) and lie: lie.lacher()
func _planer(dt: float) -> void:
	var p0 := global_position; corps.position.y = 0.10 + sin(t * 2.4) * 0.04; corps.rotation.z = sin(t * 3.1) * 0.06; var r := Vent.trouve(m, global_position + Vector3.UP * 0.3, 1.4)
	if is_instance_valid(lie) and lie and not lie.inverse: velocity = ((lie.global_position + lie.ecart + Vector3.UP * 0.15 - global_position) * 11.0).limit_length(9.0); move_and_slide(); vit = 0.0
	elif r: vit = move_toward(vit, Ruban.VITE, 8.0 * dt); global_position = r.mene(global_position, vit * dt); velocity = Vector3.ZERO
	else: vit = 0.0; velocity = Vector3(move_toward(velocity.x, 0.0, 12.0 * dt), move_toward(velocity.y, -1.0, 6.0 * dt), move_toward(velocity.z, 0.0, 12.0 * dt)); move_and_slide()
	voyage += p0.distance_to(global_position); if voyage > 1.0: timbre = true
	var nage: float = m.eau - (0.15 if id == "tortue" else float(info.get("cale", 0.42)))   # un radeau leger flotte encore
	if not m.nues and (id == "tortue" if m.lave else info.get("flotte", false)) and global_position.y < nage + 0.06 and m.hauteur(global_position.x, global_position.z) < m.eau - 0.3: global_position.y = move_toward(global_position.y, nage, dt); velocity.y = 0.0; return
	if global_position.y < m.eau - 0.4 and m.hauteur(global_position.x, global_position.z) < m.eau - 0.5: _englouti()
func _englouti() -> void: # la mer de nuages l'avale : le pot revient, ou la chose du pays rentre chez elle
	if is_instance_valid(ballon) and ballon and ballon.copie: ballon.eclater()
	m.plouf(global_position, 0.6)
	if copie: m.heros.copies.erase(self); effacer()
	else: global_position = depart; velocity = Vector3.ZERO; timbre = false
var remontees := 0
func _remonter() -> void: # peint a cheval sur une paroi, il est passe sous le sol : on le ramene vers Ougo
	var v: Vector3 = (m.heros.global_position - global_position) * Vector3(1, 0, 1); var h0: float = m.heros.global_position.y; remontees += 1
	for i in range(remontees, 13 if remontees < 12 else 0): # un peu plus loin a chaque nouvel essai
		var q := global_position + v.limit_length(minf(i * 0.25, maxf(0.0, v.length() - 0.9))); var y: float = m.hauteur(q.x, q.z)
		if y < h0 + 1.2 and y > m.eau: global_position = Vector3(q.x, y + 0.05, q.z); velocity = Vector3.ZERO; lance = Vector3.ZERO; return
	if copie: effacer()
	else: global_position = depart; velocity = Vector3.ZERO
func tient() -> bool: return ecorce != null   # Ougo est accroche a cette chose
func avant() -> Vector3: return Vector3(sin(rotation.y), 0, cos(rotation.y))
func _voleter(dt: float) -> void: # la luciole suit Ougo, un peu en arriere de son epaule
	var h: Heros = m.heros; var but := h.global_position + Vector3.UP * (1.75 + sin(t * 2.3) * 0.12) + h.devant().rotated(Vector3.UP, 2.0) * 0.85 + Vector3(sin(t * 1.1), 0, cos(t * 1.4)) * 0.22
	var v := but - global_position; global_position += v * (1.0 - exp(-5.0 * dt)) if v.length() < 12.0 else v; if v.length() > 0.15: rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), dt * 6.0)
	corps.get_node("aileG").rotation.z = sin(t * 40.0) * 0.4; corps.get_node("aileD").rotation.z = -sin(t * 40.0) * 0.4
func _filer(dt: float) -> void: # le nenuphar part tout droit des qu'on monte dessus
	var h: Heros = m.heros; var p0 := global_position; var y: float = m.eau - info.cale + sin(t * 1.6) * 0.02; var a := avant(); var dep := Vector3.ZERO; var charge: Array = []
	if h.au_sol and _dessus(h.global_position, 1.45): charge.append(h)
	for o in get_tree().get_nodes_in_group("poids"): if o is Objet and _dessus(o.global_position, 1.3): charge.append(o)
	attente = attente + dt if not charge.is_empty() else 0.0
	if is_instance_valid(lie) and lie and not lie.inverse:
		dep = ((lie.global_position + lie.ecart - global_position) * Vector3(1, 0, 1) * 6.0).limit_length(6.0) * dt
		if not _eau_libre(dep.normalized(), 1.0): dep = Vector3.ZERO
	else: vit = move_toward(vit, 5.0 if attente > 0.3 and _eau_libre(a, 1.35) else 0.0, 8.0 * dt); dep = a * vit * dt
	if dep != Vector3.ZERO and _bute(dep, charge): dep = Vector3.ZERO; vit = 0.0
	dep.y = (y - p0.y) * minf(1.0, dt * 8.0); global_position = p0 + dep
	for c in charge: if c != h and not c.is_on_floor(): c.global_position += dep   # Ougo et les pierres posees sont deja portes par move_and_slide
	if vit > 0.5 and h in charge: h.porte = 0.2
	corps.rotation.x = lerpf(corps.rotation.x, -vit * 0.012, dt * 5.0)
	if vit > 1.0: brule += dt; if brule > 0.22: brule = 0.0; m.eclaboussure(Vector3(p0.x, m.eau, p0.z) - a * 1.4, Color("#d8fff6"), 4)
	if m.hauteur(p0.x, p0.z) > m.eau + 0.05: attente = 0.0; vit = 0.0; global_position.y = maxf(global_position.y, m.hauteur(p0.x, p0.z) + 0.14)   # la maree l'a pose sur la vase
func _bute(dep: Vector3, charge: Array) -> bool: var q := PhysicsTestMotionParameters3D.new(); q.from = global_transform.translated(Vector3.UP * 0.03); q.motion = dep; q.exclude_bodies = charge.map(func(c: Node3D) -> RID: return c.get_rid()); return PhysicsServer3D.body_test_motion(get_rid(), q)
func _dessus(p: Vector3, r: float) -> bool: var v := p - global_position; return absf(v.y - 0.12) < 0.35 and Vector2(v.x, v.z).length() < r
func mou() -> bool: return info.get("flotte", false) or get("plaque") == true or (is_instance_valid(porteur) and porteur is ObjetVolcan)   # il flotte, ou la vapeur le tient : rien ne rebondit bien dessus
func sur_flotteur() -> bool: return m.danse_en(global_position) or flotteur_sous(get_world_3d(), global_position, [get_rid()])
static func flotteur_sous(w: World3D, p: Vector3, sauf: Array[RID], volcan := false) -> bool: # une chose qui flotte sous ce point, meme a travers un bloc ; on part d'un peu plus haut, car elle ballotte
	sauf = sauf.duplicate()
	for i in 4:
		var c: Dictionary = w.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.25, p + Vector3.DOWN * 1.2, 4, sauf))
		if c.is_empty() or not c.collider is Objet: return not c.is_empty() and c.collider.has_meta("mou")
		if c.collider.mou() and (not volcan or c.collider is ObjetVolcan or c.collider.porteur is ObjetVolcan): return true   # volcan : seulement la tortue et la vapeur
		p = c.collider.global_position; sauf.append(c.collider.get_rid())
	return false
func _eau_libre(a: Vector3, r: float) -> bool:
	for k: float in [-0.7, 0.0, 0.7]: var q := global_position + a.rotated(Vector3.UP, k) * r; if m.hauteur(q.x, q.z) > m.eau - 0.22: return false
	return true
func _ressort(dt: float) -> void: # la grenouille attend qu'un poids lui tombe sur le dos
	if is_instance_valid(cible) and cible is Objet and not cible.mort:
		attente += dt; if attente > 0.4: cible.lance = avant() * Heros.ELAN; cible.velocity = Vector3(0, Heros.SAUT_GRENOUILLE * (0.6 if sur_flotteur() else 1.0), 0); cible.global_position = global_position + Vector3.UP * 0.86; rebond(); cible = null; attente = 0.0
		return
	cible = null; attente = 0.0
	for o in get_tree().get_nodes_in_group("poids") + get_tree().get_nodes_in_group("piments") + get_tree().get_nodes_in_group("legers"):
		if o is Objet and o != self and not o.tient() and o.id not in ["boulet", "rondin", "tortue"] and o.lance == Vector3.ZERO and not (is_instance_valid(o.lie) and o.lie):
			var v: Vector3 = o.global_position - global_position
			if v.y > 0.6 and v.y < 1.1 and Vector2(v.x, v.z).length() < 0.75: cible = o; corps.get_node("corps").position.y = 0.16; Sons.jouer("croa", global_position); return
# ------------------------------------------------------------ la graine : un poids dessus, et elle pousse
func _dessus_a(p: Vector3, y: float, r: float) -> bool: var v := p - global_position; return absf(v.y - y) < 0.3 and Vector2(v.x, v.z).length() < r
func _charge(y: float, r: float) -> Array: # Ougo, ses betes et les choses posees dessus
	var l: Array = []; var h: Heros = m.heros
	if h.monture == null and h.au_sol and _dessus_a(h.global_position, y, r): l.append(h)
	for o in m.get_children(): if o != self and ((o is Objet and not o.mort and o.id not in ["luciole", "ptero", "boulet"] and not (id == "scarabee" and o.id == "os")) or (o is Bete and not o.mort)) and _dessus_a(o.global_position, y, r): l.append(o)
	return l
func germer(h_max := 0.0) -> void: # demarre la pousse ; sur la terre noire elle va bien plus haut
	if pousse > 0.0: return
	pousse = 2.24 if h_max == 0.0 else h_max
	for x in get_tree().get_nodes_in_group("terreau"): var v: Vector3 = x.global_position - global_position; if h_max == 0.0 and absf(v.y) < 0.8 and Vector2(v.x, v.z).length() < 1.5: pousse = float(x.d.get("pousse", 7.5)) - 0.36
	remove_from_group("liable"); if is_instance_valid(lie) and lie: lie.lacher()
	Sons.jouer("pousse", global_position, 1.0, 1.0 if pousse < 4.0 else 0.8); m.eclaboussure(global_position, Color("#a5ee5a"), 10)
func _pousser(dt: float) -> bool:
	if pousse == 0.0:
		if is_on_floor() and velocity.length() < 0.3 and lance == Vector3.ZERO: attente = attente + dt if not _charge(0.36, 1.05).is_empty() else 0.0; if attente > 0.3: if flotteur_sous(get_world_3d(), global_position, [get_rid()], true): attente = 0.0; m.astuce("graine", "Sur ce qui flotte, la graine ne prend pas racine.")
		if attente > 0.3: germer()
		return pousse > 0.0
	if haut < pousse:
		var l := _charge(0.36 + haut, 1.25); var pas := minf(pousse - haut, dt * lerpf(7.0, 1.6, clampf(haut / pousse, 0.0, 1.0)))
		for x in l: if x == m.heros and x.test_move(x.global_transform, Vector3.UP * (pas + 0.05)): pousse = haut; pas = 0.0; break   # une branche au-dessus : elle s'arrete
		for x in l: x.global_position.y += pas; if x == m.heros: x.porte = 0.2; x.velocity.y = 0.0
		haut += pas; forme.position.y = 0.18 + haut
		var f: Node3D = corps.get_node("feuille"); f.position.y = 0.36 + haut; corps.get_node("tige").scale.y = haut + 0.36; f.rotation.y = haut * 0.35
		for i in 3: var p: Node3D = corps.get_node("pousse%d" % i); var y: float = (haut + 0.3) * [0.28, 0.52, 0.76][i]; p.visible = haut > 0.5; p.position.y = y; p.scale = Vector3.ONE * clampf(haut * 0.4, 0.05, 1.0)
	return true
# ------------------------------------------------------------ le scarabee : tout droit, puis il grimpe a l'ecorce
func siege() -> Vector3: # ou se tient Ougo pendant qu'il grimpe
	var n := ecorce.global_basis.z; return global_position + n * 1.12 + Vector3.DOWN * 0.45
func _porter(dt: float) -> bool:
	var h: Heros = m.heros; var a := avant(); var pas := 0.0
	if ecorce:
		var n := ecorce.global_basis.z; var y1: float = ecorce.global_position.y + float(ecorce.d.haut)
		if grimpe == 0.0:
			global_position.y = move_toward(global_position.y, y1 + 0.1, 2.5 * dt); pas = 2.5; corps.rotation.x = lerp_angle(corps.rotation.x, -PI / 2.0, minf(1.0, dt * 8.0)); h.porte = 0.2
			if global_position.y >= y1 + 0.09: grimpe = 0.001; depart = global_position
		else: # il passe par-dessus le bord
			grimpe = minf(1.0, grimpe + dt * 1.8); var but := ecorce.global_position - n * 1.9; but.y = m.sommet(but, y1 + 1.5, y1 - 1.5) + 0.03; global_position = depart.lerp(but, grimpe) + Vector3.UP * sin(grimpe * PI) * 0.35; corps.rotation.x = lerp_angle(-PI / 2.0, 0.0, grimpe); pas = 2.0
			if grimpe >= 1.0: _descendre(); global_position = but
		if ecorce and h.monture != self: _tomber()
		_pattes(dt, pas); return true
	var l := _charge(0.86, 0.95); var ougo: bool = h in l; attente = attente + dt if not l.is_empty() else minf(attente, 0.0)
	if ougo and attente > 0.3:
		for e in get_tree().get_nodes_in_group("ecorce"):
			var r: Vector3 = e.global_basis.inverse() * (global_position - e.global_position)
			if absf(r.x) < 1.0 and r.z > 0.2 and r.z < 1.45 and absf(r.y) < 1.3 and a.dot(e.global_basis.z) < -0.7: _agripper(e, r.x); return true
	var va := attente > 0.3 and not (is_instance_valid(lie) and lie) and _sol_devant(a)
	vit = move_toward(vit, 2.7 if va else 0.0, 9.0 * dt); _pattes(dt, vit)
	collision_mask = (1 | 4) if ougo else (1 | 4 | 2)   # sans cavalier, il se pose sur Ougo comme les autres choses
	if vit < 0.05: return false
	velocity = Vector3(a.x * vit, maxf(velocity.y - 22.0 * dt, -20.0), a.z * vit); var p0 := global_position; move_and_slide()
	if is_on_wall() and Vector2(global_position.x - p0.x, global_position.z - p0.z).length() < 0.2 * vit * dt: vit = 0.0
	for x in l: if x is Objet and not x.is_on_floor(): x.global_position += global_position - p0
	if ougo: h.porte = 0.2
	return true
func _sol_devant(a: Vector3) -> bool: var p := global_position + a * 1.05; return m.sommet(p, global_position.y + 0.7, global_position.y - 0.9) > -50.0
func _agripper(e: Mecanisme, x: float) -> void:
	ecorce = e; grimpe = 0.0; vit = 0.0; velocity = Vector3.ZERO; collision_layer = 0; remove_from_group("liable"); remove_from_group("poids"); var n := e.global_basis.z; var p := e.global_position + n * 0.42 + e.global_basis.x * clampf(x, -0.6, 0.6); global_position = Vector3(p.x, global_position.y + 0.3, p.z); rotation.y = atan2(-n.x, -n.z)
	m.heros.monter(self); Sons.jouer("scarabee", global_position)
func _descendre() -> void: ecorce = null; attente = -1.6; corps.rotation.x = 0.0; collision_layer = 4; add_to_group("liable"); add_to_group("poids"); var h: Heros = m.heros; if h.monture == self: h.monture = null; h.global_position = global_position + Vector3.UP * 0.92; h.velocity = Vector3.ZERO
func _tomber() -> void: ecorce = null; attente = 0.0; corps.rotation.x = 0.0; collision_layer = 4; add_to_group("liable"); add_to_group("poids"); velocity = Vector3.ZERO   # sans son cavalier, il se laisse glisser
func _pattes(dt: float, v: float) -> void:
	brule += dt * v * 5.0; if v > 0.5 and fmod(brule, 3.0) < dt * v * 5.0: Sons.jouer("scarabee", global_position, 0.4)
	for n in corps.get_children():
		if n.name.begins_with("jambe"): n.rotation.y = sin(brule + (0.0 if n.name in ["jambeG0", "jambeD1", "jambeG2"] else PI)) * 0.35 * clampf(v, 0.0, 1.0)
		elif n.name == "tete": n.rotation.z = sin(t * 2.0) * 0.05
# ------------------------------------------------------------ le sable qui danse : ce qui est lourd s'enfonce, et reste pris quand il se tait
const PROF := 1.2
var enfoui := 0.0; var sable: Node3D; var forme_y := 0.0; var bosse: MeshInstance3D; var quitte: Array = []
func enfouir(v: float, qui: Node3D) -> void:
	v = clampf(v, 0.0, PROF)
	if enfoui <= 0.0:
		if v <= 0.0: return
		sable = qui; forme_y = forme.position.y; velocity = Vector3.ZERO; vit = 0.0; if is_instance_valid(lie) and lie: lie.lacher()
		quitte = []; for g in ["liable", "poids"]: if is_in_group(g): remove_from_group(g); quitte.append(g)
		for o in _charge(ObjetVolcan.DESSUS.get(id, 1.2), 0.95): if o is ObjetDesert and o.id == "grillon": o.porteur = self
		Sons.jouer("enfonce", global_position)
	enfoui = v; corps.position.y = -v; forme.position.y = forme_y - v; collision_layer = 4 if v < PROF * 0.85 else 0; corps.visible = v < PROF - 0.01
	if bosse == null: bosse = MeshInstance3D.new(); bosse.mesh = Modele.maillage("nuage"); bosse.material_override = Modele.mat(0.0, 0.05, 0.02); bosse.set_instance_shader_parameter("couleur", Color("#ffcf73")); bosse.scale = Vector3(2.6, 0.7, 2.6); add_child(bosse)
	bosse.visible = v >= PROF - 0.01
	if v <= 0.0: # ressorti
		for g in quitte: add_to_group(g)
		for o in get_tree().get_nodes_in_group("chanteurs"): if o is ObjetDesert and o.porteur == self: o.porteur = null; o.global_position.y = global_position.y + float(ObjetVolcan.DESSUS.get(id, 1.2)); o.velocity = Vector3.ZERO
		Sons.jouer("remonte", global_position, 0.6); m.poussiere(global_position)
func _ramper(dt: float) -> void: # le scarabee continue sa marche dessous, tant que ca danse et qu'on le chevauche
	t += dt; if id == "scarabee" and sable.danse and enfoui >= PROF and get_tree().get_nodes_in_group("chanteurs").any(func(o: Node3D) -> bool: return o is ObjetDesert and o.porteur == self): global_position += avant() * 2.7 * dt
func place_libre() -> bool: # assez de place pour ressortir ici
	var q := PhysicsShapeQueryParameters3D.new(); q.shape = forme.shape; q.transform = Transform3D(global_basis, global_position + Vector3.UP * (forme_y + 0.08)); q.collision_mask = 1 | 2 | 4 | 16; q.exclude = [get_rid(), m.terre.get_rid()]; return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
func rebond() -> void:
	if id == "grenouille": Sons.jouer("croa", global_position); Sons.jouer("rebond", global_position, 0.7); corps.get_node("corps").position.y = 0.3
	var w := create_tween(); w.tween_property(corps, "scale", Vector3(1.15, 0.6, 1.15), 0.06); w.tween_property(corps, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
func effacer() -> void:
	if mort: return
	if is_instance_valid(ballon) and ballon and not ballon.mort: var b := ballon; ballon = null; if b.copie: b.eclater(false)
	mort = true; collision_layer = 0; collision_mask = 0; for g in get_groups(): remove_from_group(g)
	m.eclaboussure(global_position + Vector3.UP * 0.5); var w := create_tween(); w.tween_property(corps, "scale", Vector3.ONE * 0.02, 0.18); w.tween_callback(queue_free)
