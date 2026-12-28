class_name Objet extends CharacterBody3D
# Chose qu'on peut peindre, empiler, tirer a la liane : bloc, rondin, tambour, feu, champilampe, pteroplume, boulet.
var m; var id := ""; var copie := true; var lie: Heros = null; var tenu := false; var vol := false
var corps: Node3D; var info: Dictionary; var t := 0.0; var depart := Vector3.ZERO; var flamme: Node3D; var mort := false; var brule := 0.0
func _ready() -> void:
	collision_layer = 4; collision_mask = 1 | 4 | 2; safe_margin = 0.01; floor_max_angle = deg_to_rad(50); depart = global_position
	var c := CollisionShape3D.new()
	if id == "boulet": info = {"cout": 0}; var s := SphereShape3D.new(); s.radius = 1.12; c.shape = s
	else: info = Empreintes.TOUT[id]
	if info.has("boite"): var s := BoxShape3D.new(); s.size = info.boite; c.shape = s; c.position.y = info.h
	if id == "ptero": var s := SphereShape3D.new(); s.radius = 0.2; c.shape = s; collision_layer = 0; collision_mask = 0
	add_child(c); corps = Modele.creer(id); add_child(corps)
	if copie: Modele.param(corps, "empreinte", 1.0); Modele.pop(corps)
	if id == "rondin": collision_mask = 1   # les rondins glissent les uns contre les autres
	if id != "ptero": add_to_group("liable")
	if id != "champilampe" and id != "ptero" and id != "feu": add_to_group("poids")
	if id == "feu" or id == "champilampe":
		add_to_group("lumiere"); var l := OmniLight3D.new(); l.position.y = 1.1; l.light_color = Color("#ff9a4a") if id == "feu" else Color("#6ff5e0"); l.light_energy = 1.5 if id == "feu" else 1.8; l.omni_range = 7.0 if id == "feu" else 9.0; l.omni_attenuation = 1.0; add_child(l); flamme = corps.get_node_or_null("flamme")
	if id == "feu": add_to_group("chaud")
func _physics_process(dt: float) -> void:
	t += dt
	if flamme: flamme.scale = Vector3(1.0 + sin(t * 13.0) * 0.07, 1.0 + sin(t * 9.0) * 0.14, 1.0 + cos(t * 11.0) * 0.07); flamme.rotation.y = t * 1.4
	if id == "ptero":
		for n in corps.get_children(): if n.name.begins_with("aile"): n.rotation.z = (sin(t * (3.0 if vol else 9.0)) * (0.15 if vol else 0.5)) * (1.0 if n.name == "aileG" else -1.0)
		return
	if mort: return
	var eau: float = m.eau; var fond: float = m.hauteur(global_position.x, global_position.z); var flotte: bool = info.get("flotte", false)
	if is_instance_valid(lie) and lie and not lie.inverse:
		var but := lie.global_position + lie.ecart; var v := (but - global_position) * 11.0; velocity = v.limit_length(9.0)
		if id == "boulet": velocity.y = -4.0; var h := Vector3(velocity.x, 0, velocity.z); if h.length() > 0.2: corps.global_rotate(Vector3.UP.cross(h).normalized(), h.length() * dt / 1.12)
	else:
		velocity.x = move_toward(velocity.x, 0, 30 * dt); velocity.z = move_toward(velocity.z, 0, 30 * dt); velocity.y = maxf(velocity.y - 22.0 * dt, -20.0)
	if flotte: # au-dessus de l'eau il se cale au niveau, meme si son bout touche la rive
		var tire: bool = is_instance_valid(lie) and lie != null; var nage := fond < eau - 0.25 and global_position.y < eau + 0.6 and not (tire and global_position.y > eau)
		collision_mask = 0 if nage and not tire else 1
		if nage: global_position.y = lerpf(global_position.y, eau - 0.42 + sin(t * 1.5) * 0.015, 0.2); velocity.y = 0.0
	if velocity.length() > 0.02: move_and_slide()
	if global_position.y < eau - 1.3 and fond < eau - 0.5 and not flotte:
		Sons.jouer("plouf", global_position); m.eclaboussure(Vector3(global_position.x, eau, global_position.z), Color("#9df5ee"))
		if copie: effacer()
		else: global_position = depart; velocity = Vector3.ZERO
func rebond() -> void:
	var w := create_tween(); w.tween_property(corps, "scale", Vector3(1.15, 0.6, 1.15), 0.06); w.tween_property(corps, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
func effacer() -> void:
	if mort: return
	mort = true; collision_layer = 0; collision_mask = 0; for g in get_groups(): remove_from_group(g)
	m.eclaboussure(global_position + Vector3.UP * 0.5); var w := create_tween(); w.tween_property(corps, "scale", Vector3.ONE * 0.02, 0.18); w.tween_callback(queue_free)
