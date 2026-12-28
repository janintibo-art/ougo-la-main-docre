class_name Objet extends CharacterBody3D
# Chose qu'on peut peindre, empiler, tirer a la liane : bloc, rondin, tambour, feu, champilampe, pteroplume, boulet.
var m; var id := ""; var copie := true; var lie: Heros = null; var tenu := false; var vol := false
var corps: Node3D; var info: Dictionary; var t := 0.0; var depart := Vector3.ZERO; var flamme: Node3D; var mort := false; var brule := 0.0
var lance := Vector3.ZERO; var attente := 0.0; var vit := 0.0; var cible: Node3D   # lance par une grenouille ; glisse du nenuphar
const LUMIERES := {"feu": ["#ff9a4a", 1.5, 7.0], "champilampe": ["#6ff5e0", 1.8, 9.0], "luciole": ["#f2ff9a", 1.9, 9.5]}
func _ready() -> void:
	collision_layer = 4; collision_mask = 1 | 4 | 2; safe_margin = 0.01; floor_max_angle = deg_to_rad(50); depart = global_position
	var c := CollisionShape3D.new()
	if id == "boulet": info = {"cout": 0}; var s := SphereShape3D.new(); s.radius = 1.12; c.shape = s
	else: info = Empreintes.TOUT[id]
	if id == "filant": var s := CylinderShape3D.new(); s.radius = 1.3; s.height = 0.24; c.shape = s
	elif info.has("boite"): var s := BoxShape3D.new(); s.size = info.boite; c.shape = s; c.position.y = info.h
	var vole: bool = id in ["ptero", "luciole"]
	if vole: var s := SphereShape3D.new(); s.radius = 0.2; c.shape = s; collision_layer = 0; collision_mask = 0
	add_child(c); corps = Modele.creer(id); add_child(corps)
	if copie: Modele.param(corps, "empreinte", 1.0); Modele.pop(corps)
	if id == "filant": collision_mask |= 32   # il bute aussi sur les tiges des dormeurs
	if id == "rondin": collision_mask = 1   # les rondins glissent les uns contre les autres
	if not vole: add_to_group("liable")
	if id not in ["champilampe", "ptero", "feu", "luciole", "filant"]: add_to_group("poids")
	if LUMIERES.has(id):
		add_to_group("lumiere"); var l := OmniLight3D.new(); l.position.y = 1.1 if id != "luciole" else 0.0; l.light_color = Color(LUMIERES[id][0]); l.light_energy = LUMIERES[id][1]; l.omni_range = LUMIERES[id][2]; l.omni_attenuation = 1.0; add_child(l); flamme = corps.get_node_or_null("flamme") if id == "feu" else null
	if id == "feu": add_to_group("chaud")
func _physics_process(dt: float) -> void:
	t += dt
	if flamme: flamme.scale = Vector3(1.0 + sin(t * 13.0) * 0.07, 1.0 + sin(t * 9.0) * 0.14, 1.0 + cos(t * 11.0) * 0.07); flamme.rotation.y = t * 1.4
	if id == "ptero":
		for n in corps.get_children(): if n.name.begins_with("aile"): n.rotation.z = (sin(t * (3.0 if vol else 9.0)) * (0.15 if vol else 0.5)) * (1.0 if n.name == "aileG" else -1.0)
		return
	if mort: return
	if id == "luciole": _voleter(dt); return
	if id == "filant": _filer(dt); return
	if id == "grenouille": _ressort(dt)
	var eau: float = m.eau; var fond: float = m.hauteur(global_position.x, global_position.z); var flotte: bool = info.get("flotte", false)
	if is_instance_valid(lie) and lie and not lie.inverse:
		var but := lie.global_position + lie.ecart; var v := (but - global_position) * 11.0; velocity = v.limit_length(9.0)
		if id == "boulet": velocity.y = -4.0; var h := Vector3(velocity.x, 0, velocity.z); if h.length() > 0.2: corps.global_rotate(Vector3.UP.cross(h).normalized(), h.length() * dt / 1.12)
	elif lance != Vector3.ZERO: # en l'air, lance par une grenouille
		velocity.x = lance.x; velocity.z = lance.z; velocity.y -= Heros.G * dt
	else:
		velocity.x = move_toward(velocity.x, 0, 30 * dt); velocity.z = move_toward(velocity.z, 0, 30 * dt); velocity.y = maxf(velocity.y - 22.0 * dt, -20.0)
	if flotte: # au-dessus de l'eau il se cale au niveau, meme si son bout touche la rive
		var tire: bool = is_instance_valid(lie) and lie != null; var nage := fond < eau - 0.25 and global_position.y < eau + 0.6 and not (tire and global_position.y > eau)
		collision_mask = 0 if nage and not tire else 1
		if nage: global_position.y = lerpf(global_position.y, eau - 0.42 + sin(t * 1.5) * 0.015, 0.2); velocity.y = 0.0; lance = Vector3.ZERO
	if velocity.length() > 0.02: move_and_slide()
	if lance != Vector3.ZERO and (is_on_floor() or is_on_wall()): lance = Vector3.ZERO; velocity = Vector3.ZERO; Sons.jouer("dalle", global_position, 0.7); m.poussiere(global_position)
	if global_position.y < eau - 1.3 and fond < eau - 0.5 and not flotte:
		Sons.jouer("plouf", global_position); m.eclaboussure(Vector3(global_position.x, eau, global_position.z), Color("#9df5ee"))
		if copie: effacer()
		else: global_position = depart; velocity = Vector3.ZERO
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
func _eau_libre(a: Vector3, r: float) -> bool:
	for k: float in [-0.7, 0.0, 0.7]: var q := global_position + a.rotated(Vector3.UP, k) * r; if m.hauteur(q.x, q.z) > m.eau - 0.22: return false
	return true
func _ressort(dt: float) -> void: # la grenouille attend qu'un poids lui tombe sur le dos
	if is_instance_valid(cible) and cible is Objet and not cible.mort:
		attente += dt; if attente > 0.4: cible.lance = avant() * Heros.ELAN; cible.velocity = Vector3(0, Heros.SAUT_GRENOUILLE, 0); cible.global_position = global_position + Vector3.UP * 0.86; rebond(); cible = null; attente = 0.0
		return
	cible = null; attente = 0.0
	for o in get_tree().get_nodes_in_group("poids"):
		if o is Objet and o != self and o.id not in ["boulet", "rondin"] and o.lance == Vector3.ZERO and not (is_instance_valid(o.lie) and o.lie):
			var v: Vector3 = o.global_position - global_position
			if v.y > 0.6 and v.y < 1.1 and Vector2(v.x, v.z).length() < 0.75: cible = o; corps.get_node("corps").position.y = 0.16; Sons.jouer("croa", global_position); return
func rebond() -> void:
	if id == "grenouille": Sons.jouer("croa", global_position); Sons.jouer("rebond", global_position, 0.7); corps.get_node("corps").position.y = 0.3
	var w := create_tween(); w.tween_property(corps, "scale", Vector3(1.15, 0.6, 1.15), 0.06); w.tween_property(corps, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
func effacer() -> void:
	if mort: return
	mort = true; collision_layer = 0; collision_mask = 0; for g in get_groups(): remove_from_group(g)
	m.eclaboussure(global_position + Vector3.UP * 0.5); var w := create_tween(); w.tween_property(corps, "scale", Vector3.ONE * 0.02, 0.18); w.tween_callback(queue_free)
