class_name MecaToundra extends MecaForet
# Les choses de la Toundra : grands souffles, abris, glace fine, cloches, murs courbes, cristaux d'aurore, murs de glace et de neige, mammoutons geles.
const CHOSES := ["vent", "abri", "fine", "cloche", "virage", "cristal", "murglace", "congere", "gele", "enclos", "igloo", "rideau"]
const CALME := 1.3; const ALERTE := 0.8; const RAFALE := 2.8   # le rythme des grands souffles
const POUSSEE := 10.0
static var verre: ShaderMaterial
var flocons: CPUParticles3D; var petits: Array = []; var vue_m: MeshInstance3D; var force_n := 0.0

static func glace() -> ShaderMaterial:
	if verre == null: verre = ShaderMaterial.new(); verre.shader = preload("res://shaders/glace.gdshader"); verre.set_shader_parameter("traits", preload("res://images/traits.png"))
	return verre
func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0)
	match g:
		"vent": t = 0.0; add_to_group("vents"); flocons = poudrerie(); add_child(flocons)
		"abri": corps = Modele.creer("abri"); add_child(corps); _solide(boite(Vector3(2.9, 2.4, 0.95)), 1.0)
		"igloo": corps = Modele.creer("igloo"); add_child(corps); _solide(cylindre(2.15, 2.6), 1.2); _solide(boite(Vector3(1.9, 1.9, 1.6)), 0.8); coll.position.z = 2.2; _lum(Color("#ffc46a"), 0.9, 6.0); lumiere.position.z = 3.4
		"fine":
			add_to_group("fine"); vue_m = MeshInstance3D.new(); add_child(vue_m); vue_m.position.y = -0.13; vue_m.material_override = glace(); vue_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if d.has("r"): var c := CylinderMesh.new(); c.top_radius = d.r; c.bottom_radius = d.r - 0.1; c.height = 0.3; c.radial_segments = 40; vue_m.mesh = c; _solide(cylindre(d.r, 0.3), -0.13)
			else: var b := BoxMesh.new(); b.size = Vector3(d.t.x, 0.3, d.t.y); vue_m.mesh = b; _solide(boite(b.size), -0.13)
		"cloche": corps = Modele.creer("cloche"); add_child(corps); _solide(cylindre(0.62, 2.1), 1.05); add_to_group("interactif"); portee = 1.8; actif = Etat.fait(id); _lum(Color("#ffe08a"), 1.2, 5.0); _tinte()
		"virage":
			corps = Modele.creer("virage"); add_child(corps); _maille("virage", corps.get_node("mur"), 16); add_to_group("virage"); tour = 0 if Etat.fait(d.get("fini", "")) else int(d.get("tour", 0)); angle = _but(); _pose_virage()
			if d.has("tour"): add_to_group("interactif"); portee = 3.4
		"cristal":
			corps = Modele.creer("cristal", 0.0, 0.03); add_child(corps); _solide(cylindre(1.5, 4.6), 2.3); add_to_group("interactif"); portee = 3.3; actif = Etat.fait(id); _lum(Color(d.c).lerp(Color.WHITE, 0.25), 3.0, 20.0); k = 1.0 if actif else 0.0; _luit()
		"murglace": corps = Modele.creer("murglace"); add_child(corps); _solide(boite(Vector3(4.9, 6, 1.2)), 2.9); if Etat.fait(id): queue_free()
		"congere": corps = Modele.creer("congere"); add_child(corps); _solide(boite(Vector3(6.8, 6, 1.7)), 2.8); if Etat.fait(id): queue_free()
		"gele":
			corps = Modele.creer("mammouton"); corps.scale = Vector3.ONE * 0.92; add_child(corps); var b := Modele.creer("cubeglace"); add_child(b); vue_m = Modele.maillages(b)[0]; vue_m.material_override = glace(); vue_m.set_instance_shader_parameter("voile", 0.42); Modele.param(corps, "pale", 0.35)
			_solide(boite(Vector3(2.0, 2.1, 2.3)), 1.0); add_to_group("interactif"); portee = 2.3; if Etat.fait(id): queue_free()
		"enclos": _peupler()
		"rideau": # un vent glace qui tombe : il arrete Ougo, pas les pierres
			_solide(boite(Vector3(d.l + 3.8, 7.2, 0.4)), 2.7, 16); flocons = poudrerie(); add_child(flocons); flocons.position.y = 3.4; flocons.amount = 60; flocons.lifetime = 0.75; flocons.direction = Vector3.DOWN; flocons.spread = 3.0; flocons.initial_velocity_min = 4.0; flocons.initial_velocity_max = 5.4; flocons.emission_box_extents = Vector3(d.l / 2.0, 0.3, 0.12); flocons.scale_amount_min = 0.35; flocons.scale_amount_max = 0.8; flocons.emitting = true

# ------------------------------------------------------------ les grands souffles : calme, alerte, rafale
static func poudrerie() -> CPUParticles3D: # neige emportee par le vent, vers +Z
	var f := CPUParticles3D.new(); f.amount = 110; f.lifetime = 0.95; f.local_coords = false; f.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; f.emission_box_extents = Vector3(9, 2.6, 8); f.direction = Vector3(0, 0, 1); f.spread = 5.0; f.initial_velocity_min = 15.0; f.initial_velocity_max = 23.0; f.gravity = Vector3.ZERO; f.scale_amount_min = 0.5; f.scale_amount_max = 1.3; f.particle_flag_align_y = true; f.emitting = false
	var c := CapsuleMesh.new(); c.radius = 0.035; c.height = 0.9; c.radial_segments = 5; c.rings = 1; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color("#fbfdff"); c.material = mt; f.mesh = c; return f
func force() -> float: # 0 au calme, 1 en pleine rafale
	var p := fmod(t, CALME + ALERTE + RAFALE) - CALME - ALERTE; return clampf(minf(p * 4.0, (RAFALE - p) * 4.0), 0.0, 1.0)
func dedans(p: Vector3) -> bool: var r := (p - global_position).rotated(Vector3.UP, -rotation.y); return absf(r.x) < d.demi.x and absf(r.z) < d.demi.y and p.y > global_position.y + float(d.get("bas", -2.0)) and p.y < global_position.y + float(d.get("haut", 14.0))
static func abrite(monde: Node3D, p: Vector3, s: Vector3) -> bool: # une pierre entre le vent et soi
	var o := p + Vector3.UP * 0.75; return not monde.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o - s * 3.0, 1 | 4)).is_empty()
func souffle(p: Vector3) -> Vector3:
	var f := force(); if f <= 0.0 or not dedans(p): return Vector3.ZERO
	return Vector3.ZERO if abrite(m, p, global_basis.z) else global_basis.z * POUSSEE * f
func _venter(dt: float) -> void:
	var h: Heros = m.heros; var f := force(); var pres := dedans(h.global_position); var p := fmod(t, CALME + ALERTE + RAFALE)
	if pres and p >= CALME and p - dt < CALME: Sons.jouer("vent", h.global_position - global_basis.z * 6.0)
	flocons.emitting = pres and p > CALME + 0.3; flocons.initial_velocity_min = 15.0 if f > 0.3 else 5.0; flocons.initial_velocity_max = 23.0 if f > 0.3 else 8.0; if pres: flocons.global_position = h.global_position + Vector3.UP * 1.8 - global_basis.z * 9.0
	if f > 0.6: for o in get_tree().get_nodes_in_group("chaud"): if o is Objet and dedans(o.global_position) and not abrite(m, o.global_position, global_basis.z):
		o.brule += dt
		if o.brule > 0.35: h.copies.erase(o); o.effacer(); Sons.jouer("fonte", o.global_position); m.hud.toast("Le vent a soufflé ton feu ! Il lui faut un abri.")

# ------------------------------------------------------------ la glace fine : elle porte un glacon, pas un Ougo
func sous(p: Vector3) -> bool:
	return coll.collision_layer != 0 and absf(p.y - global_position.y - 0.02) <= 0.35 and dans(p)
func dans(p: Vector3, marge := 0.0) -> bool:
	var r := (p - global_position).rotated(Vector3.UP, -rotation.y); return Vector2(r.x, r.z).length() < d.r + marge if d.has("r") else absf(r.x) < d.t.x / 2.0 + marge and absf(r.z) < d.t.y / 2.0 + marge
func _craquer(dt: float) -> void:
	var h: Heros = m.heros
	if reste > 0.0:
		reste -= dt; if reste <= 0.0: coll.collision_layer = 1; vue_m.visible = true; k = 0.0; Sons.jouer("choc_glace", global_position, 0.4, 1.5); create_tween().tween_property(vue_m, "scale", Vector3.ONE, 0.4).from(Vector3(0.7, 0.2, 0.7)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return
	var lourd: bool = h.au_sol and h.monture == null and sous(h.global_position); var ou := h.global_position
	if not lourd: for o in get_tree().get_nodes_in_group("poids"): if o.get("id") != "glacon" and not (o is Objet and is_instance_valid(o.porteur) and o.porteur) and sous(o.global_position): lourd = true; ou = o.global_position; break
	if not lourd and h.au_sol: for o in h._dessous(): if o is ObjetDesert and sous(o.global_position): lourd = true; ou = o.global_position; break   # un os ou une coquille ne porte pas Ougo a la place de la glace
	if lourd:
		if k <= 0.0: Sons.jouer("craque", ou)
		k += dt / 0.6
		if k >= 1.0: coll.collision_layer = 0; vue_m.visible = false; reste = 2.6; Sons.jouer("casse", ou, 0.8, 1.7); m.eclaboussure(ou, Color("#dff8ff"), 18); m.eclaboussure(ou, m.goutte)
	else: k = maxf(0.0, k - dt * 0.8)
	vue_m.set_instance_shader_parameter("fele", clampf(k, 0.0, 1.0))

# ------------------------------------------------------------ cloches, murs courbes, cristaux
func _tinte() -> void: lumiere.light_energy = 1.0 if actif else 0.0; Modele.param(corps.get_node("cloche"), "allume", 0.35 if actif else 0.0); Modele.param(corps.get_node("cloche"), "couleur", Color("#ffe9a8") if actif else Color.WHITE)
func choc(_o: Node) -> void:
	if g != "cloche" or reste > 0.0: return
	reste = 0.6; k = 1.0; Sons.jouer("cloche", global_position, 1.0, float(d.get("ton", 1.0))); m.eclaboussure(global_position + Vector3.UP * 1.4, Color("#ffe08a"))
	if not actif: actif = true; Etat.faire(id); _tinte(); if d.has("dit"): m.hud.toast(d.dit)
func _pose_virage() -> void: rotation.y = float(d.get("a", 0.0)) + angle
func sortie(s: Vector3) -> Vector3: # par ou ressort un glacon qui arrive dans le sens s ; zero : il bute
	var b := Basis(Vector3.UP, float(d.get("a", 0.0)) + _but()); return b.x if s.dot(b.z) < -0.75 else (b.z if s.dot(b.x) < -0.75 else Vector3.ZERO)
func _luit() -> void: # k = 0 endormi, 1 eveille
	Modele.param(corps.get_node("cristal"), "couleur", Color("#aab0d8").lerp(Color(d.c), k)); Modele.param(corps.get_node("cristal"), "allume", 0.55 * k); lumiere.visible = k > 0.02; lumiere.light_energy = 2.0 * k; corps.get_node("dort").visible = k < 0.5; corps.get_node("eveil").visible = k >= 0.5

func creve(v: float) -> bool: # un traineau arrive dans la congere
	if g != "congere" or fini: return false
	if v < ObjetToundra.SEUIL: Sons.jouer("pouf", global_position); m.hud.toast("Le mur de neige tient bon. Il faut arriver plus vite !"); return false
	fini = true; Etat.faire(id); coll.collision_layer = 0; corps.visible = false; Sons.jouer("congere", global_position); m.secousse(0.5)
	for i in 9: m.eclaboussure(global_position + global_basis.x * randf_range(-3, 3) + Vector3.UP * randf_range(0.4, 3.4), Color("#eef4ff"), 16)
	m.plus_tard(0.4, func() -> void: Sons.jouer("resolu", global_position); queue_free()); return true

# ------------------------------------------------------------ les mammoutons
static func liberes() -> int:
	var n := 0; for i in 5: n += int(Etat.fait("gele_%d" % (i + 1)))
	return n
func _peupler() -> void: # ceux qui sont rentres se promenent dans l'enclos
	while petits.size() < 1 + liberes(): var o := Modele.creer("mammouton"); o.scale = Vector3.ONE * 0.62; add_child(o); o.position = Vector3(sin(petits.size() * 2.1), 0, cos(petits.size() * 2.1)) * 1.4; o.set_meta("but", o.position); petits.append(o)
func _brouter(dt: float) -> void:
	for i in petits.size():
		var o: Node3D = petits[i]; var v: Vector3 = o.get_meta("but") - o.position; v.y = 0.0
		if v.length() < 0.2:
			if randf() < dt * 0.5: o.set_meta("but", Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).limit_length(1.0) * float(d.r))
		else: o.position += v.normalized() * 0.9 * dt; o.rotation.y = lerp_angle(o.rotation.y, atan2(v.x, v.z), dt * 4.0)
		var va := v.length() >= 0.2; o.position.y = m.hauteur(global_position.x + o.position.x, global_position.z + o.position.z) - global_position.y + (absf(sin(t * 6.0 + i)) * 0.06 if va else 0.0)
		for n in o.get_children(): if n.name.begins_with("jambe"): n.rotation.x = sin(t * 6.0 + i + (0.0 if n.name in ["jambeAG", "jambeRD"] else PI)) * (0.5 if va else 0.0)

func _au_chaud(r: float, large: float) -> bool: # un feu tout pres, devant
	for f in get_tree().get_nodes_in_group("chaud"): var v: Vector3 = f.global_position - global_position; if f.get("mort") != true and v.length() < r and absf(v.dot(global_basis.x)) < large and m.vent(f.global_position).length() < 4.0: return true   # un feu couche par la rafale ne chauffe pas
	return false
func invite() -> String:
	match g:
		"cloche": return "" if actif else "Taper la cloche"
		"virage": return "" if Etat.fait(d.get("fini", "")) else "Tourner le mur de glace"
		"cristal": return "" if actif else "Réveiller le Cristal d'aurore"
		"gele": return "" if fini else "Toucher la glace"
	return ""
func agir(h: Heros) -> void:
	match g:
		"cloche": h.geste = 0.5; k = 0.25; Sons.jouer("cloche", global_position, 0.25, 1.5); m.hud.parler("Ougo", ["Ding ? À peine. Ma main ne suffit pas.", "Il lui faudrait un bon coup, bien lourd et bien lancé."])
		"virage": h.geste = 0.5; tour = (tour + 1) % 4; Sons.jouer("dalle", global_position, 0.8, 1.2); m.eclaboussure(global_position, Color("#dff8ff"), 6)
		"gele": h.geste = 0.5; Sons.jouer("mammouton", global_position, 0.5, 0.8); m.hud.parler("Ougo", ["Brrr ! Un petit mammouton, pris dans la glace. Il me regarde.", "Tiens bon, petit. Il te faut un bon feu, tout près."])
		"cristal":
			actif = true; Etat.faire(id); h.geste = 1.0; Sons.jouer("cristal", global_position); m.secousse(0.4)
			for i in 6: m.eclaboussure(global_position + Vector3(randf_range(-2, 2), randf_range(1, 5), randf_range(-2, 2)), Color(d.c))
			create_tween().tween_method(func(x: float) -> void: k = x; _luit(), 0.0, 1.0, 1.4)
			var n := 0; for b in m.d.buts: n += int(Etat.fait(b[0]))
			m.hud.gain("Un Cristal d'aurore se réveille !", ("Lève les yeux : le ciel danse. Il en reste %d." % (m.d.buts.size() - n)) if n < m.d.buts.size() else m.d.buts_finis); m.jeu.garder()

func _physics_process(dt: float) -> void:
	t += dt; reste = reste - dt if g == "cloche" else reste
	match g:
		"vent": _venter(dt)
		"rideau":
			reste = maxf(0.0, reste - dt); var r: Vector3 = (m.heros.global_position - global_position).rotated(Vector3.UP, -rotation.y)
			if reste <= 0.0 and r.y > -1.0 and absf(r.z) < 0.9 and absf(r.x) < d.l: reste = 8.0; Sons.jouer("vent", m.heros.global_position); m.hud.toast("Le rideau de vent repousse Ougo. Une pierre passerait !")
		"abri": var v: float = m.rafale(global_position); corps.get_node("toile").rotation.y = sin(t * (4.0 + 14.0 * v)) * (0.5 - 0.35 * v); corps.get_node("toile").rotation.x = 0.9 * (1.0 - v)
		"fine": _craquer(dt)
		"cloche":
			k = maxf(0.0, k - dt * 0.55); corps.get_node("cloche").rotation.x = sin(t * 9.0) * 0.55 * k
			if reste <= 0.0: for o in get_tree().get_nodes_in_group("poids"): if o is Objet and (o.lance != Vector3.ZERO or o.velocity.length() > 4.5) and o.global_position.distance_to(global_position + Vector3.UP * 0.6) < 1.7: choc(o); break
		"virage": angle = lerp_angle(angle, _but(), minf(1.0, dt * 10.0)); _pose_virage()
		"cristal": if not actif: corps.rotation.z = sin(t * 0.9) * 0.012
		"murglace":
			if fini: return
			if _au_chaud(3.4, 2.7):
				k += dt
				if fmod(k, 0.4) < dt: Sons.jouer("fonte", global_position, 0.7); m.eclaboussure(global_position + global_basis.x * randf_range(-2, 2) + Vector3.UP * randf_range(0.5, 3.0), Color("#7fd4ff"), 6)
			else: k = maxf(0.0, k - dt * 4.0)   # sans feu, il regele pendant la rafale
			corps.scale = Vector3(1.0, maxf(0.05, 1.0 - k / 3.8), 1.0)
			if k > 3.4: fini = true; Etat.faire(id); Sons.jouer("resolu", global_position); queue_free()
		"gele":
			if fini: return
			if _au_chaud(2.9, 9.0):
				k += dt
				if fmod(k, 0.4) < dt: Sons.jouer("fonte", global_position, 0.7); m.eclaboussure(global_position + Vector3.UP, Color("#7fd4ff"), 6)
			else: k = maxf(0.0, k - dt * 0.4)
			vue_m.scale = Vector3.ONE * maxf(0.3, 1.0 - k / 3.2); if k > 2.0: _delivrer()
		"enclos":
			if int(t * 2.0) != int((t - dt) * 2.0): _peupler()
			_brouter(dt)
func _delivrer() -> void:
	fini = true; Etat.faire(id); coll.collision_layer = 0; vue_m.visible = false; Modele.param(corps, "pale", 0.0); Sons.jouer("mammouton", global_position); m.eclaboussure(global_position + Vector3.UP, Color("#dff8ff"), 20); m.hud.toast("Libre ! Le petit mammouton rentre au village. (%d sur 5)" % liberes()); m.jeu.garder()
	var w := create_tween(); for i in 3: w.tween_property(corps, "position:y", 0.8, 0.16).set_ease(Tween.EASE_OUT); w.tween_property(corps, "position:y", 0.0, 0.16).set_ease(Tween.EASE_IN)
	w.tween_property(corps, "scale", Vector3.ONE * 0.02, 0.3); w.tween_callback(func() -> void: m.eclaboussure(global_position + Vector3.UP * 0.5, Color("#eef4ff")); queue_free())
