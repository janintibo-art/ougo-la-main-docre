class_name Heros extends CharacterBody3D
const G := 22.0
const PAS := 5.6; const COURSE := 8.0   # seulement au sol : un saut garde la longueur pour laquelle les trous sont faits
const ELAN := 9.0; const SAUT_GRENOUILLE := 11.0   # la grenouille lance a neuf ou dix pas
const SANS_POSE := ["ptero", "luciole"]             # peintes sur Ougo, sans choisir l'endroit
var m                          # le monde
var e := Entree.new()
var corps: Node3D; var P := {}
var bloque := false            # dialogue, menu, recompense
var sur := Vector3.ZERO; var sur_haut := Vector3.ZERO; var t_sur := 0.0; var lance := Vector3.ZERO; var porte := 0.0; var anneau: MeshInstance3D
var court := false; var t_arret := 0.0; var invincible := 0.0; var t := 0.0; var marche := 0.0; var geste := 0.0
var copies: Array = []         # empreintes peintes en ce moment
var lie: Node3D = null; var ecart := Vector3.ZERO; var inverse := false
var plane: Node3D = null       # pteroplume tenu
var fantome: Node3D; var fantome_id := ""; var pose_ok := false; var pose_pos := Vector3.ZERO
var liane: MeshInstance3D; var repere: Repere; var cible_liane: Node3D; var proche: Node3D
var monture: Objet = null; var travee: Array = []   # scarabee qui grimpe ; bouts du pont a peindre
var glisse := false; var souffle := Vector3.ZERO     # les pieds sur la glace ; le vent qui le pousse
var calme := 0.0; var poils := false; var refus := ""; var couvre: ObjetDesert; var voilee := false; var tortue: ObjetVolcan = null; var canne := false; var cap_canne := 0.0; var roussi := 0.0   # la tortue sous ses pieds ; le piment pendu devant elle ; les plumes au-dessus de la lave
var sur_nuage := 0.0; var prete := false; var perche: Node3D; var apercu: Ruban; var a_nouer: Node3D; var poufs: Array = []; var ancre := Vector3.ZERO   # un nuage sous ses pieds ; un pteroplume prete ; le vent de la visee ; ce que l'oeuf-ballon va tenir ; les chutes dans la mer de nuages
var visage: Visage; var bulle: ObjetArchipel; var sous := false; var sur_fond := Vector3.ZERO; var secours := false; var agrippe := 0.0; var au_sol := false; var t_air := 0.0; var chute := 0.0; var pas_t := 0.0

func _ready() -> void:
	collision_layer = 2; collision_mask = 1 | 4 | 16; floor_max_angle = deg_to_rad(52); floor_snap_length = 0.35; safe_margin = 0.02
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.34; s.height = 1.3; c.shape = s; c.position.y = 0.65; add_child(c)
	corps = Modele.creer("ougo", 0.0, 0.02); add_child(corps)
	Modele.param(corps, "vif", 1.0)
	for n in corps.get_children(): P[n.name] = n; n.set_meta("p", n.position)
	visage = Visage.poser(corps, "ougo")
	liane = MeshInstance3D.new(); liane.mesh = ImmediateMesh.new(); liane.top_level = true; liane.visible = false
	var mt := StandardMaterial3D.new(); mt.albedo_color = Color("#4fd68a"); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; liane.material_override = mt; add_child(liane); repere = Repere.new(); add_child(repere)
	anneau = MeshInstance3D.new(); anneau.top_level = true; var to := TorusMesh.new(); to.inner_radius = 0.62; to.outer_radius = 0.80; anneau.mesh = to; var ma := mt.duplicate(); ma.albedo_color = Color("#ffe45e"); anneau.material_override = ma; anneau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; anneau.visible = false; add_child(anneau)

func _physics_process(dt: float) -> void:
	t += dt; porte = maxf(0, porte - dt); invincible = maxf(0, invincible - dt); geste = maxf(0, geste - dt); t_air = 0.0 if au_sol else t_air + dt
	copies = copies.filter(func(c): return is_instance_valid(c) and not c.is_queued_for_deletion())
	if not is_instance_valid(lie) or (lie and lie.is_queued_for_deletion()): lie = null; inverse = false
	if not is_instance_valid(plane): plane = null
	var d := e.dir.limit_length(1.0)
	if bloque: d = Vector2.ZERO; e.coups.clear()
	var courait := court; court = false; t_arret = 0.0 if d.length() > 0.3 else t_arret + dt
	if t_arret > 0.25: e.courir = false   # il s'arrete : il repartira en marchant
	var vit := 7.4 if plane and not au_sol else (5.6 if lie == null else 4.2)
	if not is_instance_valid(monture) or (monture and (monture.mort or not monture.tient())): monture = null
	if monture is ObjetDesert: _blotti(dt); return
	if monture: _cramponne(dt); return
	if m.lagon: _dans_l_eau(); if sous: vit = minf(vit, 4.6)
	_sur_sable(dt); if dans_sable: vit = minf(vit, 2.5)
	_a_dos(dt, d); if canne or calme > 0.0: d = Vector2.ZERO
	if inverse and lie:
		var but := lie.global_position + ecart; var vy := velocity.y; velocity = ((but - global_position) * 9.0).limit_length(16.0)
		if not lie.is_in_group("vole"): velocity.y = minf(velocity.y, maxf(vy - G * dt, -26.0))   # seul ce qui vole peut porter Ougo
		if global_position.distance_to(but) > 7.0: lacher()
	else:
		glisse = au_sol and m.sur_glace(global_position); souffle = m.vent(global_position) if not bloque else Vector3.ZERO   # le vent attend la fin de la lecture
		if m.lagon: agrippe = maxf(0.0, agrippe - dt); if sous and agrippe == 0.0 and not bloque: souffle = m.courant(global_position)
		if souffle.length() > 3.0 and velocity.length() > 4.0: porte = 0.2   # casque : les bords de la vue se ferment quand le vent l'emporte
		var acc := ((7.0 if d.length() > 0.1 or souffle != Vector3.ZERO else 2.6) if glisse else 50.0) if au_sol else 24.0
		if glisse: var n := get_floor_normal(); if Vector2(n.x, n.z).length() > 0.09: velocity.x += n.x * G * 0.9 * dt; velocity.z += n.z * G * 0.9 * dt; if velocity.length() > 4.0: porte = 0.2   # la pente gelee l'emporte
		court = _peut_courir(d); if court: vit = COURSE
		elif courait: _au_pas()   # il quitte le sol, ou arrive sur la glace ou dans le vent : l'elan de la course s'arrete la
		if lance != Vector3.ZERO: velocity.x = lance.x + d.x * 0.8; velocity.z = lance.z + d.y * 0.8
		else: velocity.x = move_toward(velocity.x, d.x * vit + souffle.x, acc * dt); velocity.z = move_toward(velocity.z, d.y * vit + souffle.z, acc * dt)
		velocity.y -= G * dt * (0.28 if sous else 1.0); if sous: velocity.y = maxf(velocity.y, -2.6)
		if plane and velocity.y < -1.25: velocity.y = -1.25
		if plane: for x in get_tree().get_nodes_in_group("geysers"): if x.leve > 0.5 and x.dans(global_position): velocity.y = 2.5; au_sol = false; porte = 0.2; break   # la vapeur gonfle les plumes
		if plane and not au_sol: Vent.ailes(self, dt)
		if velocity.y < -26.0: velocity.y = -26.0
	if e.prendre("saut"):
		if inverse: var tenu: bool = au_sol or lie.is_in_group("vole"); lacher(); velocity.y = 6.0 if tenu else velocity.y
		elif au_sol or t_air < 0.12:
			if court: _au_pas()
			calme = 0.0; velocity.y = 5.2 if sous else 7.6 if not dans_sable else 6.3; t_air = 1.0; au_sol = false; Sons.jouer("saut", global_position)
	if not e.tenir_saut and not sous and velocity.y > 3.0 and velocity.y < 7.6 and not inverse and lance == Vector3.ZERO: velocity.y -= G * dt * 0.8
	chute = velocity.y
	sur_nuage = maxf(0.0, sur_nuage - dt); platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING if sur_nuage > 0.0 else CharacterBody3D.PLATFORM_ON_LEAVE_ADD_VELOCITY   # le nuage qui monte n'ajoute rien au saut
	var avant := au_sol; move_and_slide(); au_sol = is_on_floor()
	if au_sol or is_on_wall() or (plane and velocity.y < 0.0): lance = Vector3.ZERO
	if avant and is_on_wall() and d.length() > 0.1 and velocity.y <= 0.1: _marche_haute(Vector3(d.x, 0, d.y).normalized() * 0.12)
	if d.length() > 0.3:
		for i in get_slide_collision_count(): # pousser un glacon
			var c := get_slide_collision(i); var o := c.get_collider(); if o is ObjetToundra and o.id == "glacon" and absf(c.get_normal().y) < 0.4 and global_position.y < o.global_position.y + 0.8 and Vector3(d.x, 0, d.y).normalized().dot(-c.get_normal()) > 0.6: o.pousser(c.get_normal()); break
	if au_sol:
		for i in get_slide_collision_count():
			var k := get_slide_collision(i).get_collider()
			if k == lie and lie and not inverse and get_slide_collision(i).get_normal().y > 0.7: lacher()   # on ne tire pas la chose qui nous porte, sinon elle vole
			if k is Objet and k.id == "grenouille" and get_slide_collision(i).get_normal().y > 0.7 and not barre(k.global_position):
				global_position.x = k.global_position.x; global_position.z = k.global_position.z; var molle: bool = k.sur_flotteur(); elancer(k.avant() * ELAN, SAUT_GRENOUILLE * (0.6 if molle else 1.0)); if molle: _mou("la grenouille s'enfonce : elle lance moins haut."); corps.rotation.y = k.rotation.y; k.rebond(); break
			if k is Objet and k.id == "tambour" and get_slide_collision(i).get_normal().y > 0.7:
				var mou: bool = k.sur_flotteur(); velocity.y = 8.0 if mou else 14.6; if mou: _mou("le tambour s'enfonce : le rebond est mou.")
				au_sol = false; t_air = 1.0; k.rebond(); Sons.jouer("rebond", global_position); break
		if au_sol and not avant and chute < -6.0: Sons.jouer("pas", global_position, 0.7); m.poussiere(global_position)
	if d.length() > 0.1:
		var a := atan2(d.x, d.y); corps.rotation.y = lerp_angle(corps.rotation.y, a, 1.0 - exp(-14.0 * dt))
	_surete(dt); _anime(dt, d.length())
	if bloque: _cacher(); return
	_proche()
	if e.prendre("agir"):
		if proche and is_instance_valid(proche): proche.agir(self)
		elif plane: poser_ptero()
		elif a_crever(): a_crever().crever()
	if e.prendre("liane"): lacher() if lie else lancer()
	if e.prendre("inverse") and lie and not lie.is_in_group("loin"): inverse = not inverse; ecart = (global_position - lie.global_position) if inverse else (lie.global_position - global_position); ecart = Vector3(0, -1.7, 0) if inverse and lie.is_in_group("vole") else ecart; Sons.jouer("liane", global_position)
	if e.prendre("effacer"): tout_effacer()
	_viser()
	if e.prendre("peindre"): peindre()
	_liane()

# ------------------------------------------------------------ le sable qui danse, et le berceau
func basculer() -> void: e.courir = not e.courir; t_arret = 0.0   # un clic a l'arret compte aussi, s'il part aussitot
func _peut_courir(d: Vector2) -> bool: # ni dans le vent, ni sur la glace, ni charge : la course ne remplace aucune empreinte
	if not (e.courir or e.tenir_course) or d.length() < 0.5 or t_air >= 0.05 or lance != Vector3.ZERO: return false
	if lie or plane or glisse or sous or dans_sable or souffle != Vector3.ZERO: return false
	return true
func _au_pas() -> void:
	var v := Vector2(velocity.x, velocity.z).limit_length(PAS); velocity.x = v.x; velocity.z = v.y; court = false
var dans_sable := false; var enlise := 0.0; var profond := 0.0
func _sur_sable(dt: float) -> void: # mou, lent ; au bout de deux secondes il recrache Ougo sur la derniere place dure
	var x: MecaDesert = m.mare_sous(global_position); dans_sable = false
	if x and x.danse and global_position.y < x.global_position.y + 1.6:
		dans_sable = au_sol and global_position.y < x.global_position.y + (0.45 if x.d.get("toujours", false) else 0.14)
		if dans_sable or (not au_sol and enlise > 0.0): enlise += dt
		elif au_sol: enlise = 0.0
	elif au_sol: enlise = 0.0
	profond = move_toward(profond, 0.3 if dans_sable else 0.0, dt * 1.5); corps.position.y = -profond
	if enlise > 2.0 and not bloque: _recracher()
func _recracher() -> void:
	enlise = 0.0; bloque = true; lacher(); poser_ptero(); velocity = Vector3.ZERO; Sons.jouer("ptoui", global_position); m.eclaboussure(global_position, Color("#ffcf73"), 16); m.astuce("ptoui", "Ptoui ! Le sable qui danse ne porte pas Ougo longtemps.")
	var w := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS); w.tween_property(m.jeu.hud, "voile", 1.0, 0.12); w.tween_callback(func() -> void: global_position = sur + Vector3.UP * 0.1; velocity = Vector3.ZERO); w.tween_property(m.jeu.hud, "voile", 0.0, 0.2); w.tween_callback(func() -> void: bloque = not m.jeu.hud.lignes.is_empty())
func _blotti(dt: float) -> void: # en boule dans la coquille : personne ne sait qu'il est la
	velocity = Vector3.ZERO; au_sol = false; t_air = 1.0; chute = 0.0; enlise = 0.0; global_position = monture.siege()
	if e.prendre("effacer"): tout_effacer(); return
	if not bloque and (e.prendre("agir") or e.prendre("saut")): sortir_coquille(); e.coups.clear(); return
	e.coups.clear(); _anime(dt, 0.0); corps.visible = false; _cacher(); liane.visible = false
func sortir_coquille() -> void: # la seule sortie : coup recu, effacer, saut, tout passe par ici
	if not is_instance_valid(monture) or not monture is ObjetDesert: return
	var c: ObjetDesert = monture; monture = null; collision_layer = 2; c.vider(); var o := c.global_position; var ou := o + Vector3.UP * 1.06; var w := get_world_3d().direct_space_state; for x in get_tree().get_nodes_in_group("ecoutent"): if x.g == "portecotes" and not x.fini: x._ecarter(false)   # il se leve : le grillon se tait, la porte se ferme avant lui
	for a: float in [0.0, PI / 2.0, -PI / 2.0, PI, PI / 4.0, -PI / 4.0]:
		var q := o + devant().rotated(Vector3.UP, a) * 1.2; var y: float = m.sommet(q, o.y + 1.3, o.y - 1.2); if y < -50.0 or y < m.eau: continue
		q.y = y + 0.04; if not w.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP * 0.6, q + Vector3.UP * 0.6, 1 | 16)).is_empty() or not w.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP * 1.25, q + Vector3.UP * 1.25, 16)).is_empty(): continue
		if test_move(Transform3D(global_basis, q), Vector3.UP * 0.03): continue
		ou = q; break
	global_position = ou; velocity = Vector3.ZERO; corps.visible = true; t_air = 1.0; Sons.jouer("coquille", ou, 0.6, 1.2)
func barre(p: Vector3) -> bool: return m.voiles and not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.25, Vector3(p.x, global_position.y + 1.25, p.z), 16)).is_empty()   # une cote basse, a hauteur de tete : Ougo debout ne la passe pas
func _rideau(p: Vector3) -> bool: return m.voiles and not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.65, p, 16)).is_empty()   # une barriere entre lui et ce point
func _a_couvrir(p: Vector3) -> ObjetDesert: # le grillon nu sur lequel la coquille va se caler
	var g: ObjetDesert = null; var r := 1.4
	for c in copies: if is_instance_valid(c) and c is ObjetDesert and c.id == "grillon" and not c.mort and c.hote == null and c.lance == Vector3.ZERO and not (is_instance_valid(c.porteur) and c.porteur) and absf(c.global_position.y - p.y) < 1.2: var d := Vector2(c.global_position.x - p.x, c.global_position.z - p.z).length(); if d < r: r = d; g = c
	return g
func monter(o: Objet) -> void: sortir_coquille(); lacher(); poser_ptero(); monture = o; lance = Vector3.ZERO; velocity = Vector3.ZERO
func _assis(dt: float) -> void: # sur le traineau, qui le porte
	velocity = Vector3.ZERO; au_sol = false; t_air = 1.0; chute = 0.0; global_position = monture.siege()
	if e.prendre("effacer"): tout_effacer(); return
	_anime(dt, 0.0); corps.rotation = Vector3(monture.corps.rotation.x, monture.cap, 0.0)
	if e.prendre("saut"): var a := Vector3(sin(monture.cap), 0, cos(monture.cap)) * monture.vit * 0.75; monture = null; global_position.y += 0.4; velocity = a + Vector3.UP * 6.5; Sons.jouer("saut", global_position)
	e.coups.clear(); _cacher(); liane.visible = false
func _cramponne(dt: float) -> void: # Ougo se tient a la corne pendant que le scarabee grimpe
	if monture.ecorce == null: _assis(dt); return
	var but := monture.siege(); global_position = global_position.lerp(but, 1.0 - exp(-18.0 * dt)); velocity = Vector3.ZERO; au_sol = false; t_air = 1.0; var n := monture.ecorce.global_basis.z; corps.rotation.y = lerp_angle(corps.rotation.y, atan2(-n.x, -n.z), minf(1.0, dt * 12.0))
	if e.prendre("saut"): monture = null; velocity = n * 4.5 + Vector3.UP * 5.0
	elif e.prendre("effacer"): tout_effacer()
	e.coups.clear(); _anime(dt, 0.0); _cacher(); liane.visible = false
func _marche_haute(av: Vector3) -> void: # petit rebord : Ougo leve le pied tout seul
	var haut := global_transform.translated(Vector3.UP * 0.45); var c := KinematicCollision3D.new()
	if test_move(global_transform, Vector3.UP * 0.45) or test_move(haut, av): return
	if test_move(haut.translated(av), Vector3.DOWN * 0.45, c) and c.get_normal().y > 0.8: global_position = haut.origin + av + c.get_travel(); au_sol = true

# ------------------------------------------------------------ la canne a piment : debout sur la tortue, un piment au bout de la liane
func _a_dos(dt: float, d: Vector2) -> void:
	tortue = null; if au_sol or t_air < 0.1: for x in get_tree().get_nodes_in_group("tortues"): if x.dessus(global_position) and not x.mort: tortue = x; break
	var oui: bool = tortue != null and is_instance_valid(lie) and lie is ObjetVolcan and lie.id == "piment" and not inverse and velocity.y < 1.0
	if oui and not canne: var v := lie.global_position - tortue.global_position; cap_canne = atan2(v.x, v.z) if Vector2(v.x, v.z).length() > 0.5 else corps.rotation.y; m.astuce("canne", "La canne à piment ! Montre où aller : la tortue court après. Pour descendre, saute !")
	if canne and not oui and tortue != null and not is_instance_valid(lie) and velocity.y < 1.0: calme = 0.6   # le chat a pris le piment : le manche ne jette pas Ougo dans la lave
	calme = maxf(0.0, calme - dt) if d.length() > 0.1 else 0.0; canne = oui
	if canne:
		if d.length() > 0.3: cap_canne = rotate_toward(cap_canne, atan2(d.x, d.y), 2.6 * dt)
		var v := tortue.global_position - global_position; ecart = Vector3(v.x, 0.8, v.z) + Vector3(sin(cap_canne), 0, cos(cap_canne)) * 3.0; corps.rotation.y = lerp_angle(corps.rotation.y, cap_canne, minf(1.0, dt * 10.0))
	if plane and m.brulant(global_position): # les plumes roussissent au-dessus de la lave
		roussi += dt; if roussi > 0.6: Sons.jouer("gresille", global_position, 0.7); m.eclaboussure(plane.global_position, m.goutte, 10); poser_ptero(); m.astuce("plumes", "La lave a roussi les plumes ! Le Ptéroplume ne vole pas au-dessus.")
	elif au_sol: roussi = 0.0
func _dessous() -> Array: # les peintures qui portent Ougo en ce moment, de haut en bas
	var l: Array = []; var p := global_position + Vector3.UP * 0.3; var sauf: Array[RID] = [get_rid()]
	for i in 5:
		var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p, p + Vector3.DOWN * 1.1, 4, sauf))
		if r.is_empty(): break
		var o: Object = r.collider; sauf.append(o.get_rid()); p = r.position + Vector3.DOWN * 0.05; if o is Objet or o is Pont: l.append(o); if o is Objet: p = o.global_position + Vector3.UP * 0.2; if is_instance_valid(o.porteur) and o.porteur: l.append(o.porteur)
	return l
func _mou(quoi: String) -> void: if not dit_mou: dit_mou = true; m.jeu.hud.toast("Sur ce qui flotte, " + quoi)
func elancer(v: Vector3, y: float) -> void: sortir_coquille(); lance = v; velocity = Vector3(v.x, y, v.z); au_sol = false; t_air = 1.0
func projeter(c: Vector3, duree := 0.9) -> void: # lance en cloche jusqu'a un point
	var v := c - global_position; elancer(Vector3(v.x, 0, v.z) / duree, v.y / duree + 0.5 * G * duree)
func arrivee(p: Vector3, a: Vector3) -> Vector3: # ou retombe ce que lance une grenouille posee en p
	var q := p + Vector3.UP * 0.86; var v := a * ELAN + Vector3.UP * SAUT_GRENOUILLE * (0.6 if Objet.flotteur_sous(get_world_3d(), p, []) else 1.0); var ou := q
	for i in 90:
		var n := q + v * 0.03; v.y -= G * 0.03; ou = n; var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(q, n, 1))
		if r: return r.position
		if n.y < m.eau: return Vector3(n.x, m.eau, n.z)
		q = n
	return ou
func devant() -> Vector3: return Vector3(sin(corps.rotation.y), 0, cos(corps.rotation.y))

# ------------------------------------------------------------ peindre une empreinte
func cout_total() -> int:
	var n := 0
	for c in copies: if is_instance_valid(c): n += int(Empreintes.TOUT[c.id].cout)
	return n
func _cacher() -> void:
	anneau.visible = false; if apercu: apercu.visible = false
	if fantome: fantome.visible = false
	cible_liane = null; proche = null
func _viser() -> void:
	var id := Etat.courant()
	anneau.visible = false; a_nouer = null; if apercu: apercu.visible = false
	if id == "" or id in SANS_POSE or (lie and not (canne and id == "feu")) or plane:
		pose_ok = false
		if fantome: fantome.visible = false
		return
	if Empreintes.TOUT[id].get("pont", false): _viser_pont(id); return
	if fantome_id != id:
		if fantome: fantome.queue_free()
		fantome = Modele.creer(id, 0.0, 0.0); fantome_id = id; m.add_child(fantome)
		var sm := ShaderMaterial.new(); sm.shader = preload("res://shaders/pose.gdshader")
		for q in Modele.maillages(fantome): q.material_override = sm; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var i: Dictionary = Empreintes.TOUT[id]; pose_ok = false; poils = false; refus = ""; couvre = null; var dos := id == "piment" and tortue != null
	var but := devant() * float(i.d); if id == "feu" and tortue != null and (canne or (not e.vise is Vector3 and m.brulant(global_position + but)) or (e.vise is Vector3 and Vector2(e.vise.x - tortue.global_position.x, e.vise.z - tortue.global_position.z).length() < 1.3)): dos = true   # une lanterne sur la carapace
	if e.vise is Vector3: but = e.vise - global_position; but.y = 0; but = but.limit_length(4.2); if but.length() < i.d: but = but.normalized() * float(i.d)
	if dos: var bord: Vector3 = (global_position + (but.normalized() * (0.75 if id == "piment" else 0.95)) - tortue.global_position) * Vector3(1, 0, 1); but = (tortue.global_position + bord.limit_length(0.8) - global_position) * Vector3(1, 0, 1)   # sur la carapace, pas dans la lave
	if i.get("radeau", false) and not e.vise is Vector3: # debout sur un radeau : le suivant se pose juste apres
		for o in copies: if o is ObjetToundra and o.plaque and Vector2(o.global_position.x - global_position.x, o.global_position.z - global_position.z).length() < 1.5 and absf(o.global_position.y + 0.3 - global_position.y) < 0.3: but = (o.global_position - global_position) * Vector3(1, 0, 1) + devant() * 3.0; break
	for f: float in [1.0, 0.85, 0.7]:
		var p := global_position + but * f; var y := surface(p, i.get("cale", 0.42) if i.get("flotte", false) or i.get("radeau", false) or (m.lave and i.get("lave", false)) else 0.0, i.get("eau", false))
		if id == "geyser" and y > -50.0 and _sur_empreinte(Vector3(p.x, y, p.z)): y = m.hauteur(p.x, p.z)   # il perce le sol sous ce qui est pose la
		for z in m.d.get("sans_pose", []): if y > z[2] and Vector2(p.x, p.z).distance_to(z[0]) < z[1]: y = -99.0; poils = true   # des poils de chat : la peinture ne tient pas
		if id == "coquille" and y > -50.0: couvre = _a_couvrir(Vector3(p.x, y, p.z)); if couvre: p = couvre.global_position; y = p.y
		if y > -50.0 and y - global_position.y < 2.7: var non: String = m.refus(id, Vector3(p.x, y, p.z)) if not (m.voiles and absf(y - m.hauteur(p.x, p.z)) < 0.3 and y > 2.0 and m.cuit.pente(p.x, p.z) > 2.0 and m.sommet(p, y + 0.5, y - 0.5) < -50.0) else "Ce mur est bien trop raide !"; if non != "": refus = non; continue
		if y > -50.0 and y - global_position.y < 2.7 and (id != "geyser" or _sol_franc(Vector3(p.x, y, p.z))): pose_pos = Vector3(p.x, y, p.z); pose_ok = true; break
	if id == "bulle": _viser_bulle(but)
	if id in ["nuagedodu", "oeufballon"]:
		_viser_leger(id, but)
		if pose_ok and not (is_instance_valid(a_nouer) and a_nouer): for z in m.d.get("sans_pose", []): if pose_pos.y > z[2] and Vector2(pose_pos.x, pose_pos.z).distance_to(z[0]) < z[1]: pose_ok = false; poils = true
	if m.nues and id in PASSENT and not pose_ok and m.hauteur(global_position.x + but.x, global_position.z + but.z) < m.eau: refus = "Ça passe à travers ! Rien ne flotte sur la mer de nuages."
	if id == "eventail" and pose_ok and _sur_du_mou(pose_pos): pose_ok = false; refus = "Elle éternue et saute par terre ! Il lui faut un sol dur."
	voilee = false; if pose_ok and (m.lave or m.voiles) and not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.65, pose_pos + Vector3.UP * 0.3, 16)).is_empty(): pose_ok = false; voilee = true   # la main d'Ougo ne traverse pas un voile de vapeur
	pointille = _un_pointille(id, global_position + but); if pointille: pose_pos = pointille.global_position; pose_ok = true; refus = ""; voilee = false; a_nouer = null
	if not pose_ok: pose_pos = global_position + but; pose_pos.y = maxf(m.hauteur(pose_pos.x, pose_pos.z), global_position.y)
	fantome.visible = proche == null or e.vise != null; fantome.global_position = pose_pos; fantome.rotation.y = pointille.rotation.y if pointille else atan2(but.x, but.z)
	for q in Modele.maillages(fantome): q.material_override.set_shader_parameter("ok", (2.0 if a_nouer else 1.0) if pose_ok else 0.0)
	if id == "eventail" and pose_ok and fantome.visible: _montrer_vent()
	if id == "crabe" and pose_ok and fantome.visible: anneau.visible = true; anneau.global_position = pose_pos + ObjetArchipel.cote_de(fantome.rotation.y) * (1.5 + 0.5 * fmod(t, 1.0)) + Vector3.UP * 0.1; anneau.scale = Vector3.ONE * (0.75 - 0.35 * fmod(t, 1.0))
	if id in ["grenouille", "chouette"] and pose_ok and fantome.visible: anneau.visible = true; anneau.global_position = (arrivee(pose_pos, but.normalized()) if id == "grenouille" else ObjetToundra.depose(m, pose_pos, but.normalized())) + Vector3.UP * 0.08; anneau.scale = Vector3.ONE * (1.0 + sin(t * 6.0) * 0.08)
var pointille: Node3D = null   # le dessin commence que la main vient finir
func _un_pointille(id: String, p: Vector3) -> Node3D:
	for x in get_tree().get_nodes_in_group("pointilles"): if x.accepte(id) and Vector2(p.x - x.global_position.x, p.z - x.global_position.z).length() < x.d.get("r", 1.5) + 0.4 and absf(x.global_position.y - global_position.y) < 2.4: return x
	return null
const PASSENT := ["rondin", "filant", "glacon", "os"]   # ce qui flotterait sur de l'eau
func _sur_du_mou(p: Vector3) -> bool: var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.2, p + Vector3.DOWN * 0.3, 4)); return not r.is_empty() and r.collider is Objet and (r.collider.id == "nuagedodu" or r.collider.leger())
func _montrer_vent() -> void: # tout le ruban est deja dessine, tournant compris
	fantome.rotation.y = Vent.aimant(m, pose_pos, fantome.rotation.y); if apercu == null: apercu = Ruban.creer(m, null, Color("#ff8a2a"), true); m.add_child(apercu)
	apercu.pied = pose_pos; apercu.dir = Vector3(sin(fantome.rotation.y), 0, cos(fantome.rotation.y)); apercu.global_transform = Transform3D(Basis(Vector3.UP, fantome.rotation.y), pose_pos); apercu.tracer(true); var touche := false
	for c in get_tree().get_nodes_in_group("cibles_vent"): if not c.prise() and apercu.touche(c.cible(), c.rayon_c()): touche = true; break
	apercu.set_instance_shader_parameter("couleur", Color("#3fe08a") if touche else Color("#ff8a2a"))
func _viser_bulle(but: Vector3) -> void: # autour d'une chose lourde et noyee, sinon autour d'Ougo
	var o := ObjetFalaises.proche_lourd(m, global_position + but, 1.3); refus = ""; pose_ok = false
	if o is Objet and o.global_position.y < m.eau - 0.6 and o.info.has("boite") and not (is_instance_valid(o.bulle) and o.bulle): a_nouer = o; pose_pos = o.global_position; pose_ok = true; return
	pose_pos = global_position; if is_instance_valid(bulle) and bulle: pose_pos = global_position + but; refus = "Ougo est déjà dans une bulle. Vise une pierre noyée !"; return
	pose_ok = true
func _viser_leger(id: String, but: Vector3) -> void: # le nuage au ras du vide ; l'oeuf qui cherche a quoi se nouer
	pose_ok = false; refus = ""; var bas := global_position.y
	if id == "nuagedodu":
		but = but.limit_length(2.2)
		if not au_sol or not _dessous().is_empty(): pose_pos = global_position + but; refus = "Il lui faut un départ de roche. Descends d'abord !" if au_sol else ""; return
		for f: float in [1.0, 0.85, 0.7, 0.5]:
			var p := global_position + but * f; if m.hauteur(p.x, p.z) > bas + 0.7 or m.brulant(p): continue
			var y: float = m.sommet(p, bas + 0.9, bas - 0.8); p.y = maxf(y, bas - 0.55) if y > -50.0 else bas - 0.55; if p.y < m.eau - 0.2: continue
			var q := PhysicsShapeQueryParameters3D.new(); var s := CylinderShape3D.new(); s.radius = 0.8; s.height = 0.3; q.shape = s; q.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * 0.45); q.collision_mask = 1 | 4; q.exclude = [m.terre.get_rid()]
			if not get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty(): continue
			var u := but.normalized(); if m.hauteur(p.x, p.z) < bas - 0.6: for k in 9: # il se colle au bord : pas de trou entre la falaise et lui
				if m.hauteur(p.x - u.x * 0.75, p.z - u.z * 0.75) > bas - 0.3 or m.hauteur(p.x - u.x * 0.1, p.z - u.z * 0.1) > p.y + 0.3: break
				p -= u * 0.1
			pose_pos = p; pose_ok = true; return
		pose_pos = global_position + but; return
	var o := ObjetFalaises.proche_lourd(m, global_position + but, 1.6)
	if o: a_nouer = o; pose_pos = o.global_position + Vector3.UP * (ObjetFalaises.hauteur_de(o) + 0.3); pose_ok = pose_pos.y - bas < 4.2; if pose_ok: return
	a_nouer = null
	for f: float in [1.0, 0.8, 0.6]:
		var p := global_position + but * f; var y := surface(p, 0.0)
		if y > -50.0 and y - bas < 2.7 and y > bas - 6.0: pose_pos = Vector3(p.x, y + 0.5, p.z); pose_ok = true; return
		var r := Vent.trouve(m, p + Vector3.UP * 0.6, 1.4); if r: pose_pos = p + Vector3.UP * 0.6; pose_ok = true; return
	pose_pos = global_position + but + Vector3.UP * 0.5; refus = "Il lui faut un sol, un souffle de vent, ou quelque chose de lourd à tenir."
func _rids(l: Array) -> Array[RID]:
	var r: Array[RID] = []
	for c in l: if c is CollisionObject3D: r.append(c.get_rid())
	return r
func _sur_empreinte(p: Vector3) -> bool: var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.2, p + Vector3.DOWN * 0.2, 4)); return not r.is_empty() and r.collider in copies and r.collider.id != "geyser"
func _sol_franc(p: Vector3) -> bool: # un geyser ne perce que le vrai sol, a plat, loin d'un autre
	for o in get_tree().get_nodes_in_group("geysers"): if o not in copies and o.global_position.distance_to(p) < 1.6: return false
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.4, p + Vector3.DOWN * 0.4, 1 | 4, _rids(copies))); return not r.is_empty() and r.collider == m.terre and r.normal.y > 0.94
func _viser_pont(id: String) -> void:
	if fantome_id != id:
		if fantome: fantome.queue_free()
		fantome = Modele.creer(id, 0.0, 0.0); fantome_id = id; m.add_child(fantome); var sm := ShaderMaterial.new(); sm.shader = preload("res://shaders/pose.gdshader")
		for q in Modele.maillages(fantome): q.material_override = sm; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var a := devant(); if e.vise is Vector3: a = e.vise - global_position; a.y = 0; a = a.normalized() if a.length() > 0.3 else devant()
	travee = _travee(a) if au_sol and not m.d.has("sans_pont") else []; refus = ""; voilee = false; if m.voiles and not travee.is_empty(): refus = m.refus(id, travee[1]) + m.refus(id, travee[0]); voilee = _rideau(travee[1] + Vector3.UP * 0.3); if refus != "" or voilee: travee = []
	pose_ok = not travee.is_empty()
	var p: Vector3 = travee[0] if pose_ok else global_position + a * 0.6; var q2: Vector3 = travee[1] if pose_ok else global_position + a * 3.6; var d := q2 - p
	fantome.visible = pose_ok and (proche == null or e.vise != null); fantome.global_transform = Transform3D(Basis.looking_at(-d.normalized()).scaled_local(Vector3(1.15, 1.0, d.length() / 3.0)), (p + q2) / 2.0 + Vector3.DOWN * 0.25)
	for q in Modele.maillages(fantome): q.material_override.set_shader_parameter("ok", 1.0 if pose_ok else 0.0)
const PORTEE_PONT := 8.4
func _travee(a: Vector3) -> Array: # [bord, autre rive] si un vide s'ouvre devant Ougo
	var y0 := global_position.y; var bord := -1.0; var s := 0.0; var y1 := y0
	while s < 3.4:
		var p := global_position + a * s; var y: float = m.sommet(p, y1 + 0.7, y1 - 0.75)
		if y < -50.0 or y < m.eau - 0.3: bord = s; break
		y1 = y; var q: float = m.sommet(p + a * 0.4, y + 0.7, y - 0.65)
		if q < -50.0 or q < m.eau - 0.3: bord = s + 0.4; break   # la pente devient trop raide : le pont part d'ici, en haut
		s += 0.1
	if bord < 0.0 or m.hauteur(global_position.x + a.x * bord, global_position.z + a.z * bord) > y1 + 0.7: return []
	var de := global_position + a * maxf(bord - 0.4, 0.0); de.y = m.sommet(de, y1 + 0.7, y1 - 0.8); if de.y < -50.0: de.y = y1
	var oeil := de + Vector3.UP * 0.35; var fin := oeil + a * (PORTEE_PONT + bord - maxf(bord - 0.4, 0.0)); var mur := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(oeil, fin, 1)); var l_mur := 99.0
	if mur and mur.normal.y < 0.6: l_mur = oeil.distance_to(mur.position)
	s = 1.2
	while s <= PORTEE_PONT:
		var p := de + a * (s + 0.4)
		if s + 0.4 > l_mur: # un mur ou un tronc : la liane passe sur le bord s'il est tout pres, sinon elle s'y accroche
			for k: float in [0.7, 1.0, 1.3]: var c := de + a * (l_mur + k); var yc: float = m.sommet(c, de.y + clampf(l_mur * 0.4, 0.3, 2.9), de.y); c.y = yc; if yc > -50.0: return [de, c]
			return [de, de + a * (l_mur - 0.05)] if l_mur > 1.6 and _terre(de) else []
		var h: float = clampf(s * 0.40, 0.3, 2.9); var y: float = m.sommet(p, de.y + h, de.y - h)
		if y > -50.0 and y > m.eau: # l'autre rive : on mord un peu dessus
			var b := p + a * 0.35; p.y = y; b.y = m.sommet(b, y + 0.4, y - 0.4); return [de, b if b.y > -50.0 else p]
		s += 0.15
	return []
func _terre(p: Vector3) -> bool: # un vrai sol sous les pieds : depuis une peinture, la liane ne tient pas sur un mur nu (sinon on grimpe sans fin)
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.3, p + Vector3.DOWN * 0.6, 1 | 4))
	return not r.is_empty() and not (r.collider is Objet or (r.collider is Pont and r.collider.copie))
func surface(p: Vector3, cale: float, que_eau := false) -> float: # cale = enfoncement de ce qui flotte, 0 sinon
	var sol: float = m.hauteur(p.x, p.z); var y := sol
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, global_position.y + 3.4, p.z), Vector3(p.x, sol - 0.5, p.z), 1 | 4)
	if sol < global_position.y + 3.0:
		var r := get_world_3d().direct_space_state.intersect_ray(q)
		if r: y = maxf(r.position.y, sol)
	var eau: float = m.eau
	if m.lagon and sous: return y
	if m.nues and y < eau: return -99.0   # rien ne flotte sur les nuages
	if que_eau: return eau - cale if y < eau - 0.3 else -99.0
	if y < eau: 
		if cale == 0.0: return -99.0 if y < eau - 0.5 else y
		y = eau - cale
	return y
func peindre() -> void:
	var id := Etat.courant()
	if id == "": m.hud.toast("Ougo ne connaît encore aucune empreinte. Touche une chose marquée d'une main."); return
	if lie and not (canne and id == "feu"): return
	if plane: poser_ptero(); return
	var i: Dictionary = Empreintes.TOUT[id]
	if id == "tortue" and (tortue in copies or _dessous().any(func(o: Node) -> bool: return o in copies and o is ObjetVolcan and o.id == "tortue")): Sons.jouer("non", global_position); m.hud.toast("Ougo est déjà debout sur une tortue. Une seule à la fois !"); return
	if id == "tortue" and not au_sol and m.brulant(global_position): Sons.jouer("non", global_position); m.hud.toast("En plein saut, la main tremble. Peins la tortue depuis la rive !"); return
	if id == "luciole": for c in copies: if c.id == "luciole": m.hud.toast("Une luciole te suit déjà."); return
	var sur_lui: bool = id in SANS_POSE
	if not sur_lui and not pose_ok:
		Sons.jouer("non", global_position); if refus != "": m.hud.toast(refus)
		elif voilee and m.voiles: m.hud.toast(m.d.get("voile_dit", "Les côtes de Grand-Père arrêtent la main d'Ougo."))
		elif i.get("pont", false): m.hud.toast(m.d.sans_pont if m.d.has("sans_pont") else "Il faut un vide devant toi, et une autre rive à moins de huit pas.")
		elif voilee: m.hud.toast("La vapeur brouille tout ! Ougo ne peut pas peindre de l'autre côté.")
		elif poils: m.hud.toast(m.d.poils_dit if m.d.has("poils_dit") else "Il y a des poils de chat partout ! La peinture ne tient pas.")
		elif id == "geyser": m.astuce("geyser", "Un geyser ne perce que le vrai sol, bien plat.")
		return
	if not sur_lui and is_instance_valid(pointille) and pointille and not pointille.fini and pointille.accepte(id) and pointille.d.e != id: Sons.jouer("non", global_position); m.eclaboussure(pointille.global_position + Vector3.UP * 0.6, Color("#cfc8e6"), 10); m.hud.toast("Non, ce n'est pas ça. La peinture coule et s'en va."); return
	if not sur_lui and is_instance_valid(pointille) and pointille and not pointille.fini and pointille.d.e == id: geste = 0.45; Sons.jouer("peindre", global_position); pointille._remplir(null, self); pointille = null; return
	var garde: Array = (_dessous() if m.lave or m.nues or sur_nuage > 0.0 else []) + ([a_nouer] if id in ["oeufballon", "bulle"] and is_instance_valid(a_nouer) and a_nouer else [bulle] if sous and is_instance_valid(bulle) else [])   # au-dessus de la lave, ce qui porte Ougo ne s'efface pas
	var reste := int(i.cout); for c in copies: if c in garde: reste += int(Empreintes.TOUT[c.id].cout)
	if reste > Etat.ocre_max: Sons.jouer("non", global_position); m.hud.toast("Il ne reste que ce qui porte Ougo. Descends d'abord !"); return   # on refuse avant d'effacer quoi que ce soit
	if id in ["tortue", "geyser"]: var porte := _dessous(); for c in copies.duplicate(): if c.id == id and c not in porte: copies.erase(c); c.effacer()   # une seule tortue, un seul geyser a la fois
	while cout_total() + int(i.cout) > Etat.ocre_max and not copies.is_empty(): # la plus ancienne s'efface
		var vieille: Node3D = null; for c in copies: if c not in garde: vieille = c; break
		if vieille == null: return
		copies.erase(vieille); vieille.effacer()
	var o: Node3D = m.creer_pont(travee[0], travee[1]) if i.get("pont", false) else m.creer_copie(id, pose_pos if not sur_lui else global_position + Vector3.UP * 1.6 + (devant() * 0.8 if id == "luciole" else Vector3.ZERO), corps.rotation.y if not fantome or sur_lui else fantome.rotation.y)
	if id == "bulle": o.tenir(a_nouer if is_instance_valid(a_nouer) and a_nouer else self)
	if id == "coquille" and couvre and is_instance_valid(couvre) and couvre.hote == null: o.couvrir(couvre)
	if id == "oeufballon" and a_nouer and is_instance_valid(a_nouer): o.nouer(a_nouer)
	copies.append(o); geste = 0.45; Sons.jouer("peindre", global_position); m.eclaboussure(o.global_position + Vector3.UP * 0.6); if i.get("pont", false): Sons.jouer("pont", global_position)
	if id == "ptero": plane = o; o.tenu = true; prete = false
func preter() -> void: # des plumes pretees par un perchoir : aucun pot
	poser_ptero(); plane = m.creer_copie("ptero", global_position + Vector3.UP * 1.6, corps.rotation.y); plane.tenu = true; prete = true; Sons.jouer("peindre", global_position)
func poser_ptero() -> void:
	if plane: copies.erase(plane); plane.effacer(); plane = null
func tout_effacer() -> void:
	sortir_coquille(); lacher(); poser_ptero(); monture = null
	if not copies.is_empty(): Sons.jouer("effacer", global_position)
	var garde: Node3D = bulle if sous and is_instance_valid(bulle) else null   # au fond, on ne lui enleve pas son air
	for c in copies: if is_instance_valid(c) and c != garde: c.effacer()
	copies.clear(); if garde: copies.append(garde)

# ------------------------------------------------------------ liane
func _cherche_liane() -> Node3D:
	var mieux: Node3D = null; var s := 1e9
	for o in get_tree().get_nodes_in_group("liable"):
		if o.is_queued_for_deletion() or (o is Objet and o.id == "filant" and o._dessus(global_position, 1.45)): continue   # jamais la feuille ou l'on se tient
		if m.voiles and _rideau(o.global_position + Vector3.UP * 0.4): continue
		var v: Vector3 = o.global_position - global_position; var l := Vector2(v.x, v.z).length(); var vol: bool = o.is_in_group("vole") or o.is_in_group("loin")
		if o is Objet and v.y < -0.25 and l < 1.3: continue   # ni la chose sous ses pieds
		if l > (8.0 if vol else 6.5) or absf(v.y) > (6.0 if vol else 3.5): continue
		var angle := devant().angle_to(Vector3(v.x, 0, v.z).normalized()) if l > 0.2 else 0.0
		if e.vise is Vector3: l = Vector2(e.vise.x - o.global_position.x, e.vise.z - o.global_position.z).length(); angle = 0.0
		if vol: angle = minf(angle, 1.0)
		if o is Mecanisme: l -= 3.0   # la libellule passe avant les copies posees a cote
		if angle < 1.3 and l + angle * 2.0 < s: s = l + angle * 2.0; mieux = o
	return mieux
func lancer() -> void:
	var o := _cherche_liane()
	if o == null: Sons.jouer("non", global_position); return
	lie = o; ecart = o.global_position - global_position; inverse = false; geste = 0.4; Sons.jouer("liane", global_position)
	if not Etat.fait("liane_lancee"): Etat.faire("liane_lancee"); m.hud.toast("Accroché ! Marche : il te suit. Avec " + m.jeu.touche("inverse") + ", c'est toi qui le suis." if o is Objet else "Accroché ! Recule pour tirer." if o.is_in_group("loin") else "Accroché ! Avec " + m.jeu.touche("inverse") + ", laisse-toi emmener.")
	if o is Objet: o.lie = self
	if o is ObjetVolcan and o.id == "piment": var p := Vector3(ecart.x, 0, ecart.z); if p.length() < 2.8: p = (p.normalized() if p.length() > 0.2 else devant()) * 2.8; ecart = Vector3(p.x, ecart.y, p.z)   # au bout du fil, assez loin pour qu'un chat bondisse dessus sans ecraser Ougo
var dit_mou := false
func lacher() -> void:
	if is_instance_valid(lie) and lie is Objet: lie.lie = null
	lie = null; inverse = false; liane.visible = false
func appel() -> bool: return cible_liane != null and is_instance_valid(cible_liane) and not bloque and not (monture or canne or plane) and (cible_liane.is_in_group("vole") or cible_liane.get("id") == "boulet")   # ce qu'on propose d'attraper
func _main() -> Vector3:
	if m.jeu.premiere_personne: return global_position + Vector3.UP * (0.54 * m.jeu.vr.oeil() if m.jeu.vr else 0.62) + devant().cross(Vector3.UP) * 0.42 + devant() * 0.2   # elle part de la main droite, pas du milieu de la vue
	return global_position + Vector3.UP * 0.7 + devant() * 0.3
func _liane() -> void:
	cible_liane = null if lie else _cherche_liane()
	if not Etat.fait("su_liane") and (Etat.fait("vu_meme") or appel()) and not bloque and m.jeu.joue and m.hud.ecran == "" and m.hud.lignes.is_empty() and m.hud.g_t <= 0.0: Etat.faire("su_liane"); m.hud.carte_liane()   # apres Meme Silex, ou devant la premiere chose a attraper
	repere.suivre(get_physics_process_delta_time(), _main(), cible_liane if appel() else null)
	if appel() and cible_liane is Mecanisme: m.astuce("libellule", "La grande libellule est tout près ! Lance ta liane avec " + m.jeu.touche("liane") + ".")
	liane.visible = lie != null
	if lie == null: return
	if not inverse and global_position.distance_to(lie.global_position) > 10.0: lacher(); return
	if m.voiles and _rideau(lie.global_position + Vector3.UP * 0.4):
		if m.nues and lie is Objet: lie.velocity = Vector3.ZERO   # le filet arrete aussi son elan
		lacher(); Sons.jouer("non", global_position); m.astuce("coupe", "La liane ne passe pas à travers. Elle s'est décrochée."); return
	var im: ImmediateMesh = liane.mesh; im.clear_surfaces(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	liane.global_transform = Transform3D.IDENTITY
	var a := _main(); var b: Vector3 = lie.global_position + Vector3.UP * (0.0 if lie.is_in_group("vole") or lie.get("id") == "boulet" else 0.5)
	var c: Vector3 = Vector3.UP.cross(b - a).normalized() if (b - a).cross(Vector3.UP).length() > 0.05 else Vector3.RIGHT
	for i in 25:
		var k := i / 24.0; var p := a.lerp(b, k) + Vector3.DOWN * sin(k * PI) * 0.35 + c * sin(k * 20.0 + t * 6.0) * 0.07 * sin(k * PI)
		im.surface_add_vertex(p + Vector3.UP * 0.055); im.surface_add_vertex(p - Vector3.UP * 0.055)
	im.surface_end(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 25:
		var k := i / 24.0; var p := a.lerp(b, k) + Vector3.DOWN * sin(k * PI) * 0.35 + c * sin(k * 20.0 + t * 6.0) * 0.07 * sin(k * PI)
		im.surface_add_vertex(p + c * 0.055); im.surface_add_vertex(p - c * 0.055)
	im.surface_end()

# ------------------------------------------------------------ interactions, vie
func _proche() -> void:
	proche = null; var s := 1e9
	for o in get_tree().get_nodes_in_group("interactif"):
		var v: Vector3 = o.global_position - global_position; var r: float = o.portee
		if absf(v.y) > (6.5 if o is Auvent and o.etat == "boude" else 2.2) or Vector2(v.x, v.z).length() > r: continue
		if o.invite() == "": continue
		var k := Vector2(v.x, v.z).length() - r
		if k < s: s = k; proche = o
func a_crever() -> ObjetArchipel: # une pierre montee par une bulle, assez pres pour la crever d'un geste
	if m.lagon: for c in copies: if is_instance_valid(c) and c is ObjetArchipel and c.id == "bulle" and is_instance_valid(c.hote) and c.hote is Objet and c.t > 0.6 and c.global_position.distance_to(global_position) < 22.0: return c
	return null
func regonfler() -> void: # une epine a creve sa bulle : le petit poisson le ramene au dernier endroit tranquille
	if sur_fond == Vector3.ZERO or secours: return
	bloque = true; secours = true; lacher(); velocity = Vector3.ZERO; var w := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS); w.tween_property(m.jeu.hud, "voile", 1.0, 0.15)
	w.tween_callback(func() -> void: global_position = sur_fond + Vector3.UP * 0.1; velocity = Vector3.ZERO; var b: ObjetArchipel = m.creer_copie("bulle", global_position, 0.0); copies.append(b); b.tenir(self); sous = true; secours = false; Sons.jouer("oeuf_gonfle", global_position))
	w.tween_property(m.jeu.hud, "voile", 0.0, 0.3); w.tween_callback(func() -> void: bloque = not m.jeu.hud.lignes.is_empty())
func _surete(dt: float) -> void:
	var p := global_position; var h: float = m.hauteur(p.x, p.z)
	if sous and au_sol and absf(p.y - h) < 0.3 and agrippe == 0.0 and souffle == Vector3.ZERO and get_tree().get_nodes_in_group("oursins").all(func(x: MecaArchipel) -> bool: return not x.pique(p, 1.2)): sur_fond = p
	if au_sol and h > m.eau + 0.12 and absf(p.y - h) < 0.4 and m.mare_sous(p) == null:
		t_sur += dt
		if t_sur > 0.25 and not (m.nues and _bord(p, 0.5)): sur = p; t_sur = 0.0; if m.nues and not _bord(p, 3.0): ancre = p
		if t_sur == 0.0: if h > float(m.d.eau) + 0.12: sur_haut = p
	if h > m.eau + 0.12 and p.y < h - 1.0 and monture == null: # enfonce par une tortue ou un couvercle qui redescend : il ressort juste a cote
		for i in 16:
			var q := p + Vector3(sin(i * PI / 4.0), 0, cos(i * PI / 4.0)) * (1.8 if i < 8 else 2.6); q.y = m.hauteur(q.x, q.z) + 0.08
			if absf(q.y - h) < 0.7 and not test_move(Transform3D(global_basis, q), Vector3.UP * 0.02): global_position = q; velocity = Vector3.ZERO; return
	var noye: bool = p.y < m.eau - (0.3 if m.lave else 0.55) and h < m.eau - 0.4
	if m.nues and noye: _pouf(); return
	if m.lagon and noye:
		if is_instance_valid(bulle) and bulle: noye = false
		else: _pouf(); return
	if noye or p.y < h - 4.0:
		if not noye: lacher(); poser_ptero(); velocity = Vector3.ZERO; lance = Vector3.ZERO; global_position = sur + Vector3.UP * 0.1; return   # serre dans une paroi par une chose peinte : ce n'est pas sa faute, aucune flamme perdue
		m.plouf(p); if m.lave: m.astuce("aie", "Aïe aïe aïe, mes orteils ! La lave porte la pierre, pas Ougo.")
		lacher(); poser_ptero(); velocity = Vector3.ZERO; lance = Vector3.ZERO
		if m.hauteur(sur.x, sur.z) < m.eau: sur = sur_haut if sur_haut != Vector3.ZERO else Vector3(m.d.depart)
		global_position = sur + Vector3.UP * 0.1; blesser(1, Vector3.ZERO, invincible <= 0.0)   # pousse a l'eau par un coup : une seule flamme
func _dans_l_eau() -> void: # la tete sous la surface
	if not is_instance_valid(bulle): bulle = null
	var s: bool = bulle != null and global_position.y + 0.9 < m.eau; if s != sous: sous = s; m.plouf(global_position, 0.8)
func _pouf() -> void: # la mer de nuages ne fait jamais mal : elle rend Ougo a la falaise
	if secours: return
	bloque = true; secours = true; lacher(); poser_ptero(); velocity = Vector3.ZERO; lance = Vector3.ZERO; m.plouf(global_position); m.eclaboussure(global_position, Color("#fff4f8"), 18); m.astuce("sansbulle", "Glou ! Ougo remonte tout doucement. Pour rester dessous, il lui faut une bulle d'air.") if m.lagon else m.astuce("pouf", "Hop ! Auvent passe dessous et te repose tout doux." if Etat.fait("auvent") and m.nom == "falaises" else "Pouf ! La mer de nuages rattrape toujours. Tomber n'est pas grave.")
	poufs = poufs.filter(func(x: Array) -> bool: return t - x[0] < 20.0 and x[1].distance_to(sur) < 3.0); poufs.append([t, sur]); var ou := (ancre if ancre != Vector3.ZERO else _ancrage()) if poufs.size() >= 3 else sur; if poufs.size() >= 3: poufs.clear()
	var w := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS); w.tween_property(m.jeu.hud, "voile", 1.0, 0.12); w.tween_callback(func() -> void: global_position = ou + Vector3.UP * 0.1; velocity = Vector3.ZERO; secours = false); w.tween_property(m.jeu.hud, "voile", 0.0, 0.25); w.tween_callback(func() -> void: bloque = not m.jeu.hud.lignes.is_empty())
func _ancrage() -> Vector3: # partie reprise pres du vide : le grand rocher le plus proche
	for r in range(1, 24):
		for i in 16:
			var q := sur + Vector3(sin(i * TAU / 16.0), 0, cos(i * TAU / 16.0)) * r; q.y = m.hauteur(q.x, q.z)
			if q.y > m.eau + 0.12 and absf(q.y - sur.y) < 2.0 and not _bord(q, 3.0) and not test_move(Transform3D(global_basis, q + Vector3.UP * 0.1), Vector3.UP * 0.02): return q
	return sur
func _bord(p: Vector3, r: float) -> bool: # le vide est a moins de r metres
	for i in 8: if m.hauteur(p.x + sin(i * PI / 4.0) * r, p.z + cos(i * PI / 4.0) * r) < p.y - 0.9: return true
	return false
func blesser(n: int, de := Vector3.ZERO, force := false) -> void:
	if (invincible > 0.0 and not force) or bloque: return
	sortir_coquille()
	Etat.vie -= n; invincible = 1.6; Etat.change.emit(); Sons.jouer("aie", global_position); m.secousse(0.25)
	if de != Vector3.ZERO: var v := global_position - de; v.y = 0; velocity = v.normalized() * 8.0 + Vector3.UP * 5.0
	if Etat.vie <= 0: m.jeu.evanoui()

func _anime(dt: float, d: float) -> void:
	var v := Vector2(velocity.x, velocity.z).length(); marche += v * dt * 2.6
	var s := sin(marche) * clampf(v / 5.0, 0, 1); var r := sin(t * 2.4) * 0.02
	if not au_sol and not inverse: P.jambeG.rotation.x = 0.5; P.jambeD.rotation.x = -0.6; P.brasG.rotation.x = lerpf(P.brasG.rotation.x, -2.4, 0.2); P.brasD.rotation.x = P.brasG.rotation.x
	else: P.jambeG.rotation.x = s * 0.9; P.jambeD.rotation.x = -s * 0.9; P.brasG.rotation.x = lerpf(P.brasG.rotation.x, -s * 0.9, 0.4); P.brasD.rotation.x = lerpf(P.brasD.rotation.x, s * 0.9, 0.4)
	if monture and monture.ecorce == null: P.jambeG.rotation.x = -1.35; P.jambeD.rotation.x = -1.35; P.brasG.rotation.x = -1.2 - 0.15 * sin(t * 9.0); P.brasD.rotation.x = P.brasG.rotation.x
	elif plane or inverse or monture: P.brasG.rotation.x = -3.0; P.brasD.rotation.x = -3.0
	elif lie: P.brasG.rotation.x = -1.4; P.brasD.rotation.x = -1.4
	if geste > 0.0: P.brasD.rotation.x = -1.6; P.brasD.rotation.z = sin(geste * 22.0) * 0.7
	else: P.brasD.rotation.z = 0.0
	P.tete.position = P.tete.get_meta("p") + Vector3(0, absf(sin(marche)) * 0.045 * clampf(v / 5.0, 0, 1) + r, 0); P.tete.rotation.z = s * 0.05; P.corps.position = P.corps.get_meta("p") + Vector3(0, absf(sin(marche)) * 0.03 * clampf(v / 5.0, 0, 1), 0)
	corps.rotation.x = lerpf(corps.rotation.x, 0.5 if plane and not au_sol else (1.35 if glisse and v > 7.0 else (0.30 if court else d * 0.10)), 0.12)   # sur une pente gelee, il finit sur le ventre
	corps.visible = (invincible <= 0.0 or fmod(invincible, 0.2) > 0.08) and not m.jeu.premiere_personne
	if au_sol and v > 1.0:
		pas_t += v * dt
		if pas_t > (3.0 if glisse else (2.1 if court else 1.5)): pas_t = 0.0; if court: m.eclaboussure(global_position, Color("#efe3c8"), 3)
		if pas_t == 0.0: Sons.jouer("glisse" if glisse else "pas", global_position, 0.35)
	if plane: plane.global_position = global_position + Vector3.UP * 1.55; plane.rotation.y = corps.rotation.y; plane.vol = not au_sol
