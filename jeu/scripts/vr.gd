class_name Vr extends XROrigin3D
# Casque. Deux vues : la maquette (le monde est une table vivante) et « dans la peau d'Ougo ».
const MAQUETTE := 5.0
var jeu; var hud: Hud; var reel := false; var cam: XRCamera3D; var G: XRController3D; var D: XRController3D
var vue: SubViewport; var ecran: MeshInstance3D; var rayon: MeshInstance3D; var cible: MeshInstance3D; var outils: Array[Node3D] = []
var cap := 0.0; var ancre := Vector3.ZERO; var tete0 := Vector3(0, 1.6, 0); var cap0 := 0.0; var avant := {}; var cran := false; var cran_y := false; var nav := 0.0; var voile: MeshInstance3D; var noir := 0.0; var tunnel := 0.0; var recentre := 3; var t := 0.0; var accroche := false; var tourne := false
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; process_priority = 10; cam = XRCamera3D.new(); cam.near = 0.05; cam.far = 500; add_child(cam)
	G = XRController3D.new(); G.tracker = "left_hand"; G.pose = "aim"; D = XRController3D.new(); D.tracker = "right_hand"; D.pose = "aim"; add_child(G); add_child(D)
	for c in [G, D]: var o := Modele.creer("main", 0.0, 0.02); o.rotation = Vector3(-PI / 2, 0, 0); Modele.param(o, "couleur", Color("#ff5a30") if c == D else Color("#f3a878")); o.set_meta("e", 0.10); for q in Modele.maillages(o): q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.add_child(o); outils.append(o)
	vue = SubViewport.new(); vue.size = Vector2i(1600, 900); vue.transparent_bg = true; vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vue); vue.add_child(hud)
	ecran = MeshInstance3D.new(); ecran.top_level = true; var q := QuadMesh.new(); q.size = Vector2(1.6, 0.9); ecran.mesh = q; var m := ShaderMaterial.new(); m.shader = preload("res://shaders/panneau_vr.gdshader"); m.set_shader_parameter("page", vue.get_texture()); m.set_shader_parameter("points", 8 if Etat.finesse == 2 else 4); m.render_priority = 20; ecran.material_override = m; ecran.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(ecran)
	if reel and Etat.finesse < 2: # casque seul : le casque affiche lui-meme la page des textes, a sa finesse a lui. Dessinee dans le decor puis redressee avec lui, elle etait floue et ondulait
		couche = OpenXRCompositionLayerQuad.new(); couche.quad_size = q.size; couche.alpha_blend = true; couche.sort_order = 1; couche.layer_viewport = vue; add_child(couche)
	rayon = _trait(Color("#ffb347")); cible = MeshInstance3D.new(); cible.top_level = true; var to := TorusMesh.new(); to.inner_radius = 0.30; to.outer_radius = 0.42; cible.mesh = to; cible.material_override = rayon.material_override; cible.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(cible)
	voile = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.3; s.height = 0.6; s.flip_faces = true; voile.mesh = s; var mv := ShaderMaterial.new(); mv.shader = preload("res://shaders/voile_vr.gdshader"); mv.render_priority = 30; voile.material_override = mv; cam.add_child(voile)
	var x := XRServer.find_interface("OpenXR")
	if reel and x and x.has_signal("pose_recentered"): x.pose_recentered.connect(recentrer)
	if reel and x and x.has_signal("session_stopping"): x.session_stopping.connect(func() -> void: if jeu.joue: jeu.garder())   # sortie par le menu du casque
	if reel and x and x.has_signal("session_visible"): x.session_visible.connect(func() -> void: if jeu.joue and hud.ecran == "" and hud.lignes.is_empty() and not get_tree().paused: jeu.pause())   # le menu du casque est ouvert : le jeu attend
	if reel and x: x.session_begun.connect(_cadence.bind(x)); if x.has_signal("refresh_rate_changed"): x.refresh_rate_changed.connect(func(_f: float) -> void: _cadence(x))
	if reel and Etat.finesse < 2: var ecr := get_viewport(); ecr.vrs_mode = Viewport.VRS_XR; ecr.msaa_3d = Viewport.MSAA_2X; nettete()
	world_scale = MAQUETTE
func _trait(c: Color) -> MeshInstance3D:
	var r := MeshInstance3D.new(); r.top_level = true; var cy := CylinderMesh.new(); cy.top_radius = 0.02; cy.bottom_radius = 0.02; cy.height = 1.0; cy.radial_segments = 6; r.mesh = cy; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = c; r.material_override = m; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(r); return r
func recentrer() -> void: recentre = 3
func nettete() -> void: # casque seul. Vue nette : les bords a peine alleges, toujours pareil. Vue rapide : bords tres alleges, et le casque regle leur finesse sans arret
	var x := XRServer.find_interface("OpenXR"); if not (reel and x and Etat.finesse < 2): return
	x.foveation_with_subsampled_images = false; var net: bool = Etat.reglages.net or Etat.finesse == 1; x.foveation_dynamic = not net; x.foveation_level = 2 if Etat.finesse == 1 else 1 if net else 3   # Quest 3 : toujours net
	if Etat.finesse == 0: x.render_target_size_multiplier = 0.9 if net else 0.75   # Quest 2 : une taille fixe a sa force, pour que l'image ne change jamais de finesse en route
func _cadence(x: Object) -> void: # un pas de physique par image du casque, sinon le decor tremble a 72 ou 120 Hz
	if Etat.finesse < 2 and reel and x.get_display_refresh_rate() > 72.5: x.set_display_refresh_rate(72.0)   # casque seul : une image toutes les 14 ms
	if Etat.finesse < 2 and reel and x.has_method("set_gpu_level"): x.set_gpu_level(2); x.set_cpu_level(2)   # la carte du casque a sa bonne vitesse tout le temps, sans attendre que l'image traine
	nettete(); var f: float = x.get_display_refresh_rate(); if f >= 60.0: Engine.physics_ticks_per_second = clampi(roundi(f), 60, 144)
func changer_vue() -> void: jeu.premiere_personne = not jeu.premiere_personne; _echelle(); voile.visible = true; voile.scale = Vector3.ONE * world_scale; voile.material_override.set_shader_parameter("noir", 1.0)
func _echelle() -> void:
	world_scale = 0.8 + 0.35 * float(Etat.reglages.vr_taille) if jeu.premiere_personne else MAQUETTE; noir = 1.0; recentre = 3
	if jeu.heros: jeu.heros.corps.visible = not jeu.premiere_personne   # meme en pause : sinon on voit l'interieur de sa tete
func changer_taille() -> void: # petite : les yeux d'Ougo ; moyenne, grande : on regarde le monde de plus haut
	Etat.reglages.vr_taille = {0.0: 0.5, 0.5: 1.0}.get(snappedf(Etat.reglages.vr_taille, 0.5), 0.0); Etat.garder_reglages(); if jeu.premiere_personne: _echelle()
func oeil() -> float: # la hauteur des yeux dans sa peau, sous les plafonds bas, et sous l'eau quand il y est
	var h: Heros = jeu.heros; var e := 1.15 + 0.7 * float(Etat.reglages.vr_taille); var p := h.global_position
	if e > 1.15:
		var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.65, p + Vector3.UP * (e + 0.2), 1); q.exclude = [h.get_rid()]; var x := get_world_3d().direct_space_state.intersect_ray(q)
		if x: e = maxf(1.15, x.position.y - p.y - 0.2)
		if h.sous: e = minf(e, maxf(1.15, jeu.monde.eau - 0.25 - p.y))
	return e
func _front(c: XRController3D, b: String, analog := false) -> bool:
	var v: bool = c.get_float(b) > 0.55 if analog else c.is_button_pressed(b); var k := str(c.tracker) + b; var f: bool = v and not avant.get(k, false); avant[k] = v if not analog else (v or (avant.get(k, false) and c.get_float(b) > 0.35)); return f
func _voulu() -> Vector3:
	var h: Vector3 = jeu.heros.global_position
	var mo: Objet = jeu.heros.monture if is_instance_valid(jeu.heros.monture) else null
	if jeu.premiere_personne: return h + Vector3.UP * (1.05 if mo is ObjetDesert else oeil()) + (mo.ecorce.global_basis.z * 0.9 if mo and mo.ecorce else Vector3.ZERO)   # accroche au scarabee, on recule pour ne pas avoir le nez dessus
	return h + _recul(h, Vector3(sin(cap), 0, cos(cap)))
func _recul(h: Vector3, dir: Vector3) -> Vector3: # ou se met la vue de la maquette. Une petite butte derriere Ougo : elle monte un peu. Un mur : elle se rapproche de lui, sans jamais grimper dessus
	var pr: PackedFloat32Array = []
	for i in 17: pr.append(jeu.monde.mur(h.x + dir.x * (i + 1) * 0.36, h.z + dir.z * (i + 1) * 0.36) - h.y)
	for r: float in [0.0, 0.5, 1.0, 1.5]: if _libre(pr, 5.6, 4.4 + r) and not jeu.monde.barre(h, h + dir * 5.6 + Vector3.UP * (4.4 + r)): return dir * 5.6 + Vector3.UP * (4.4 + r)
	var d := 5.4
	while d > 0.3:
		var e := lerpf(2.1, 4.4, d / 5.6); if _libre(pr, d, e) and not jeu.monde.barre(h, h + dir * d + Vector3.UP * e): return dir * d + Vector3.UP * e
		d -= 0.2
	return dir * 0.2 + Vector3.UP * 2.2
func _libre(pr: PackedFloat32Array, d: float, e: float) -> bool: # rien entre la tete d'Ougo et la vue posee a d metres derriere lui, e plus haut
	for i in pr.size():
		var x := (i + 1) * 0.36; if x > d + 0.45: return true
		if pr[i] + 0.4 > lerpf(1.3, e, minf(x / d, 1.0)): return false
	return true
func _cache(p: Vector3, h: Vector3) -> bool: # le decor est entre Ougo et la vue
	for i in range(3, 9): var q := (h + Vector3.UP * 1.3).lerp(p, i / 8.0); if jeu.monde.mur(q.x, q.z) + 0.15 > q.y: return true
	return jeu.monde.barre(h, p, 0.1)
var voulu0 := Vector3.ZERO; var couche: OpenXRCompositionLayerQuad; var page := Transform3D.IDENTITY; var page_suit := true   # la page des textes, dans la piece (en metres)
func _placer(p: Vector3) -> void: # la tete recentree doit se trouver en p, tournee vers cap
	basis = Basis(Vector3.UP, cap - cap0); global_position = p - basis * (tete0 * world_scale)
func _process(dt: float) -> void:
	t += dt
	if jeu.heros == null: return
	var h: Heros = jeu.heros; var menu: bool = hud.ecran != ""
	if recentre > 0:
		recentre -= 1; tete0 = cam.position / world_scale; cap0 = cam.basis.get_euler().y; ancre = _voulu()
	var v := _voulu(); var ancre0 := ancre; var emporte := h.lance != Vector3.ZERO or h.porte > 0.0
	tunnel = move_toward(tunnel, 0.0 if menu or not Etat.reglages.vr_halo else (1.0 if jeu.premiere_personne and (emporte or tourne) else (0.6 if tourne or (jeu.premiere_personne and h.court) else 0.0)), dt * 4.0)
	if jeu.premiere_personne and h.lance != Vector3.ZERO and not menu and not Etat.reglages.vr_doux: noir = 1.0   # confort : on ferme les yeux pendant le bond
	elif jeu.premiere_personne and ancre.distance_to(v) > 2.0: ancre = v; noir = 1.0
	elif jeu.premiere_personne: ancre = Vector3(v.x, lerpf(ancre.y, v.y, 1 - exp(-12 * dt)), v.z) if absf(ancre.y - v.y) < 3.0 else v
	elif Etat.reglages.vr_doux: ancre = ancre.lerp(v, 1 - exp(-((22.0 if tourne else 5.0) if _cache(ancre, h.global_position) else 3.2) * dt)) if ancre.distance_to(v) < 14.0 else v
	elif emporte: # en traineau, des sauts longs, qui se posent en avant d'Ougo : la vue ne clignote pas, et il reste sous les yeux
		var vue := -Vector3(sin(cap), 0, cos(cap)); var e := ancre - v; var f := e.dot(vue)
		if f > 3.4 or f < -8.0 or (e * Vector3(1, 0, 1) - vue * f).length() > 4.6 or absf(e.y) > 4.6: # on anticipe sa course ; s'il ne fait que monter, on le rejoint
			var u := (v - voulu0) * Vector3(1, 0, 1); var s := u.normalized() * 8.0 if u.length() > 1.5 * dt else Vector3.ZERO; var fs := s.dot(vue); ancre = v + vue * minf(fs, 1.5) + (s - vue * fs).limit_length(4.0); noir = 1.0
	elif ancre.distance_to(v) > (0.5 if _cache(ancre, h.global_position) else 3.4): ancre = v; noir = 1.0
	voulu0 = v
	var ac: bool = jeu.premiere_personne and is_instance_valid(h.monture) and h.monture.ecorce != null
	if ac != accroche: accroche = ac; ancre = v; noir = 1.0   # le scarabee s'agrippe ou lache : la vue bouge d'un coup, les yeux fermes
	_placer(ancre); noir = maxf(0.0, noir - dt * 4.0); var cache := maxf(noir, hud.voile); voile.material_override.set_shader_parameter("noir", cache); voile.material_override.set_shader_parameter("tunnel", tunnel); voile.visible = maxf(cache, tunnel) > 0.01; voile.scale = Vector3.ONE * world_scale
	for o in outils: o.scale = Vector3.ONE * o.get_meta("e") * world_scale
	# panneau : pose dans la piece, devant soi. Il ne bouge pas tant qu'on le regarde a peu pres ; si on se tourne ou se deplace, il revient devant. Un panneau qui suit sans arret rend les lettres floues
	var tete := cam.position / world_scale; var a := cam.basis.get_euler().y; var ep := tete + Vector3(-sin(a), 0, -cos(a)) * (1.5 if menu or not jeu.joue else 1.45) + Vector3.DOWN * (0.10 if menu or not jeu.joue else 0.22)
	var ec := page.origin.distance_to(ep); if ec > 0.55: page_suit = true   # environ vingt degres
	elif ec < 0.02: page_suit = false
	if page_suit: var tr := Basis.looking_at(ep - tete, Vector3.UP); var k := 1.0 if ec > 3.0 else 1 - exp(-6 * dt); page = Transform3D(Basis(page.basis.get_rotation_quaternion().slerp(tr.get_rotation_quaternion(), k)), page.origin.lerp(ep, k))
	ecran.global_transform = global_transform * Transform3D(page.basis, page.origin * world_scale).scaled_local(Vector3.ONE * world_scale)
	if couche: couche.transform = page; ecran.visible = not (couche.visible and couche.is_natively_supported())
	_commandes(dt, h, menu)
func _commandes(dt: float, h: Heros, menu: bool) -> void:
	var sg := G.get_vector2("primary"); var sd := D.get_vector2("primary"); if sg.length() < 0.18: sg = Vector2.ZERO
	var A := _front(D, "ax_button"); var B := _front(D, "by_button"); var X := _front(G, "ax_button"); var Y := _front(G, "by_button"); var tir := _front(D, "trigger", true); var pr := _front(D, "grip", true); var tg := _front(G, "trigger", true); var pg := _front(G, "grip", true); var M := _front(G, "menu_button"); var C := _front(G, "primary_click")
	rayon.visible = false; cible.visible = false; tourne = false
	if menu:
		var pt: Variant = _ecran_vise(); var dessus := false
		if pt is Vector2: dessus = hud.survol(pt)
		nav -= dt; var st := sg if sg.length() > sd.length() else sd
		if st.length() > 0.6 and nav <= 0.0: nav = 0.25; hud.nav(int(signf(st.x)) if absf(st.x) > absf(st.y) else 0, int(-signf(st.y)) if absf(st.y) >= absf(st.x) else 0)
		if A or (tir and (dessus or hud.ecran in ["carte", "fin"])): hud.valider()
		elif pr and hud.ecran == "roue": hud.favori()
		elif (M or B or X) and jeu.joue: jeu.fermer()
		return
	if not jeu.joue or jeu.occupe: return
	if not hud.lignes.is_empty():
		if A or B or tir: hud.suite()
		return
	var base := cam.global_basis.get_euler().y; h.e.dir = Vector2(sg.x, -sg.y).rotated(-base); h.e.tenir_saut = D.is_button_pressed("ax_button")
	if Etat.reglages.vr_tourne: # en continu : la vue tourne autour d'Ougo
		var r := sd.x if absf(sd.x) > 0.2 and absf(sd.x) > absf(sd.y) else 0.0; tourne = r != 0.0
		if tourne: var q := -r * dt * 1.7; cap += q; ancre = h.global_position + (ancre - h.global_position).rotated(Vector3.UP, q)
	elif absf(sd.x) > 0.7 and absf(sd.x) > absf(sd.y):
		if not cran: cran = true; cap -= signf(sd.x) * PI / 6; ancre = _voulu(); noir = 0.6
	elif absf(sd.x) < 0.3: cran = false
	var vp: float = jeu.monde.vers_piste()   # la longue piste tourne : la vue tourne avec elle, en continu ou par crans, comme le stick
	if vp < INF and not tourne:
		var e := wrapf(vp - cap, -PI, PI)
		if Etat.reglages.vr_tourne: var q := clampf(e * 2.6, -1.5, 1.5) * dt; tourne = absf(q) > 0.15 * dt; cap += q; ancre = h.global_position + (ancre - h.global_position).rotated(Vector3.UP, q)
		elif absf(e) > PI / 7: cap += signf(e) * PI / 6; ancre = _voulu(); noir = 0.6
	if absf(sd.y) > 0.7 and absf(sd.y) > absf(sd.x):
		if not cran_y: cran_y = true; Etat.tourner(1 if sd.y < 0 else -1); Sons.jouer("mot", h.global_position)
	elif absf(sd.y) < 0.3: cran_y = false
	if C: h.basculer(); G.trigger_haptic_pulse("haptic", 0, 0.3, 0.05, 0)
	if A: h.e.coup("saut")
	if B: h.e.coup("agir")
	if tir: h.e.coup("peindre"); D.trigger_haptic_pulse("haptic", 0, 0.5, 0.08, 0)
	if pr: h.e.coup("liane"); D.trigger_haptic_pulse("haptic", 0, 0.3, 0.06, 0)
	if tg: h.e.coup("effacer")
	if pg: h.e.coup("inverse")
	if Y: changer_vue(); return
	if X or M: jeu.commun(false, false, X, false, M); return
	# laser vers le sol
	var o := D.global_position; var di := -D.global_basis.z.normalized(); h.e.vise = null
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + di * 45.0, 1 | 4)); var f := o + di * 6.0
	if r and not jeu.premiere_personne and r.collider.collision_layer & 64 and o.distance_to(r.position) < o.distance_to(h.global_position): # le tronc qui cache Ougo est troue : le laser passe aussi
		var q := PhysicsRayQueryParameters3D.create(o, o + di * 45.0, 1 | 4); q.exclude = [r.rid]; r = get_world_3d().direct_space_state.intersect_ray(q)
	if r: f = r.position; h.e.vise = f
	if di.y < -0.02: var te: float = (jeu.monde.eau - o.y) / di.y; if te > 0 and (not r or te < o.distance_to(r.position)): f = o + di * te; h.e.vise = f
	_tendre(rayon, o, f); cible.visible = h.e.vise != null; cible.global_position = f + Vector3.UP * 0.05
func _tendre(n: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var l := a.distance_to(b); if l < 0.05: return
	n.visible = true; var y := (b - a) / l; var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized(); var e := world_scale * 0.12; n.global_transform = Transform3D(Basis(x * e, y * l, x.cross(y) * e), (a + b) / 2)
func _ecran_vise() -> Variant:
	var o := D.global_position; var di := -D.global_basis.z.normalized(); var pl := Plane(ecran.global_basis.z.normalized(), ecran.global_position); var x: Variant = pl.intersects_ray(o, di)
	if x == null: return null
	_tendre(rayon, o, x); var l: Vector3 = ecran.global_transform.affine_inverse() * (x as Vector3); return Vector2((l.x / 1.6 + 0.5) * 1600, (0.5 - l.y / 0.9) * 900)
