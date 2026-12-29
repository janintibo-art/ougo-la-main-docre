class_name Baleine extends Node3D
# La Baleine Pale : elle retient son souffle depuis si longtemps qu'elle a oublie comment on fait. Trois bouchons de Blanc : une bulle emporte le premier, un crabe pince le deuxieme, et pour le troisieme on respire avec elle.
var m; var d: Dictionary; var id := "baleine"; var portee := 4.6
var corps: Node3D; var t := 0.0; var etat := "dort"; var coups := 0; var fini := false; var centre := Vector3.ZERO; var bouchon: Objet; var souffles := 0; var phase := 0.0; var gonfle := 0.0; var bat := 0.0; var battait := false; var dit := false; var loin_t := 0.0; var pince := 0.0
const DOS := 4.65; const SALLE := 17.0
func _ready() -> void: # l'origine est sur son dos : c'est la qu'Ougo travaille
	global_position.y += DOS; rotation.y = PI; centre = global_position; add_to_group("interactif"); add_to_group("flots"); corps = Modele.creer("baleine", 0.0, 0.05); corps.position.y = -DOS; add_child(corps); for n in corps.get_children(): n.set_meta("p", n.position)
	fini = Etat.fait("baleine"); coups = 3 if fini else 0; _couleur(); if fini: corps.visible = false; return   # elle nage dehors
	var b := StaticBody3D.new(); b.collision_layer = 1 | 16; b.collision_mask = 0; var c := CollisionShape3D.new(); var me: MeshInstance3D = corps.get_node("corps"); c.shape = me.mesh.create_trimesh_shape(); c.shape.backface_collision = true; b.add_child(c); add_child(b); c.position = corps.position + me.position
	corps.get_node("bouchon0").visible = false; _poser_bouchon()
func _poser_bouchon() -> void: bouchon = Objet.new(); bouchon.m = m; bouchon.id = "bouchonblanc"; bouchon.copie = false; m.add_child.call_deferred(bouchon); bouchon.position = global_position + global_basis * Vector3(0, 0.12, 2.9)
func _couleur() -> void: # le ventre et les nageoires, puis le corps, enfin les joues
	for n in corps.get_children(): var nom := str(n.name); Modele.param(n, "pale", 0.0 if coups >= 3 or (coups >= 1 and (nom.begins_with("nageoire") or nom == "queue")) or nom.begins_with("bouchon") else (0.4 if coups == 2 else 0.8))
	corps.get_node("yeux").visible = coups > 0; corps.get_node("baisse").visible = coups == 0
	for i in 3: corps.get_node("bouchon%d" % i).visible = i > 0 and coups <= i
	if coups == 0: corps.get_node("corps").set_instance_shader_parameter("couleur", Color.WHITE)
func conseil() -> String:
	if fini or etat == "libre": return "Écoute-la"
	return ["Le premier bouchon est lourd. Comment soulève-t-on ce qui est lourd ?", "Ses nageoires brassent tout. Qui tient bon dans le courant, et sait pincer ?", "Pose ta main sur son dos, et respire avec elle"][mini(coups, 2)]
func invite() -> String: return "" if fini or etat != "calme" else ("Respirer avec elle" if souffles == 0 else "Encore une fois")
func agir(h: Heros) -> void: # aucun echec possible : il suffit d'etre la
	if etat != "calme": return
	etat = "respire"; phase = 0.0; dit = true; h.bloque = true; h.lacher(); h.velocity = Vector3.ZERO; Sons.jouer("baleine_inspire", global_position); m.hud.toast(["On inspire…", "Encore. Tout doucement…", "Et maintenant, un grand…"][souffles])
func pousse_en(p: Vector3) -> Vector3: # ce que ses nageoires et ses frissons donnent sur son dos
	if fini or p.y > m.eau - 0.4 or p.y < global_position.y - 1.4: return Vector3.ZERO
	var v := p - global_position; if absf(v.x) > 3.4 or absf(v.z) > 6.5: return Vector3.ZERO
	return Vector3(signf(sin(t * 0.9)) * 7.0, 0, 0) * bat if coups == 1 else Vector3.ZERO
func _pop(i: int) -> void:
	coups = i + 1; dit = true; _couleur(); m.secousse(0.4); Sons.jouer("baleine_pop", global_position); var p := global_position + global_basis * Vector3(0, 0.5, [2.9, 0.9, -1.0][i]); for k in 4: m.eclaboussure(p + Vector3.UP * k * 0.4, Color("#e4fdff"), 14)
	if i == 1: etat = "calme"; Sons.musique("baleine_calme"); m.hud.toast("Pinc ! Elle ouvre des yeux ronds. Et ses nageoires se posent.")
	elif i == 0: m.hud.toast("Le bouchon s'envole ! Elle frissonne, et ses nageoires se mettent à battre.")
func _physics_process(dt: float) -> void:
	t += dt; if fini and etat != "libre": return
	var h: Heros = m.heros; var ph := h.global_position; var plat := Vector2(ph.x - centre.x, ph.z - centre.z).length()
	if etat == "dort" and plat < SALLE: etat = "guette" if coups < 2 else "calme"; Sons.musique("baleine"); Sons.jouer("baleine_grogne", global_position); m.hud.toast("La Baleine Pâle ! Elle a les joues gonflées, et elle tremble.")
	loin_t = loin_t + dt if plat > 26.0 else 0.0
	if loin_t > 1.0 and etat in ["guette", "calme"]: _oublier()
	bat = move_toward(bat, 1.0 if coups == 1 and etat == "guette" and absf(sin(t * 0.9)) > 0.68 else 0.0, dt * 3.0)
	if bat > 0.5 and not battait: Sons.jouer("baleine_brasse", global_position, 0.7)
	battait = bat > 0.5
	match coups:
		0: if etat == "guette" and is_instance_valid(bouchon) and is_instance_valid(bouchon.bulle) and bouchon.bulle and bouchon.global_position.y > global_position.y + 0.75: _pop(0)
		1: # un crabe pose tout pres finit toujours par pincer, meme sans cavalier
			var la := false; if etat == "guette": for c in h.copies: if is_instance_valid(c) and c is ObjetArchipel and c.id == "crabe" and c.is_on_floor() and c.global_position.distance_to(global_position + global_basis * Vector3(0, -0.3, 0.9)) < 2.6: la = true
			pince = pince + dt if la else 0.0
			if pince > 0.7: pince = 0.0; _pop(1)
	if etat == "respire": _respirer(dt, h)
	_posture(dt)
func _respirer(dt: float, h: Heros) -> void:
	phase += dt; h.velocity = Vector3.ZERO; h.corps.rotation.x = lerpf(h.corps.rotation.x, -1.35, dt * 5.0)   # couche sur son dos, le nez en l'air
	if phase > 2.0 and phase - dt <= 2.0: Sons.jouer("baleine_souffle", global_position, 0.6 + 0.2 * souffles)
	if phase > 2.0 and fmod(phase, 0.3) < dt: m.eclaboussure(global_position + global_basis * Vector3(0, 0.6, 1.0 - souffles), Color("#e4fdff"), 6)
	if phase < 4.2: return
	souffles += 1; h.corps.rotation.x = 0.0
	if souffles < 3: etat = "calme"; h.bloque = false; return
	_finir()
func _finir() -> void:
	fini = true; etat = "libre"; coups = 3; _couleur(); Etat.vie = Etat.vie_max; Etat.faire("baleine"); Etat.change.emit(); m.jeu.garder(); Sons.jouer("gagne", global_position); Sons.jouer("baleine_chant", global_position); m.secousse(0.8); var h: Heros = m.heros; h.bloque = true
	var e := CPUParticles3D.new(); e.amount = 90; e.lifetime = 1.9; e.direction = Vector3.UP; e.spread = 9.0; e.initial_velocity_min = 9.0; e.initial_velocity_max = 13.0; e.gravity = Vector3.DOWN * 9.0; e.scale_amount_min = 0.6; e.scale_amount_max = 1.8; var s := SphereMesh.new(); s.radius = 0.14; s.height = 0.28; s.radial_segments = 8; s.rings = 4; s.material = BulleBlanche.uni(Color("#dffcff")); e.mesh = s; add_child(e); e.position = Vector3(0, 0.6, 0.4)
	m.hud.gain("La Baleine a retrouvé son souffle !", "Et toutes ses couleurs."); m.plus_tard(2.6, func() -> void: m.boss_fini())
func _oublier() -> void:
	etat = "dort"; coups = 0; souffles = 0; bat = 0.0; loin_t = 0.0; _couleur(); Sons.musique(m.d.musique); if is_instance_valid(bouchon): bouchon.queue_free()
	_poser_bouchon(); if dit: dit = false; m.hud.toast("Elle a repris son souffle. Dans le mauvais sens.")
func _posture(dt: float) -> void:
	var q := 1.0 - exp(-5.0 * dt); var but := 0.5 + 0.5 * sin(t * 1.2)
	if etat == "respire": but = smoothstep(0.0, 2.0, phase) * 2.2 if phase < 2.0 else 2.2 - smoothstep(2.0, 4.0, phase) * 2.6
	gonfle = lerpf(gonfle, but, q); var fr := sin(t * 31.0) * 0.006 if coups < 2 and fmod(t, 5.0) < 0.9 else 0.0   # elle tremble de tout retenir
	corps.scale = Vector3(1.0 + 0.012 * gonfle + fr, 1.0, 1.0 + fr)
	for s in [["G", 1.0], ["D", -1.0]]: var n: Node3D = corps.get_node("nageoire" + s[0]); n.rotation.z = s[1] * (sin(t * 5.2) * 0.42 * bat + sin(t * 0.9) * 0.05); n.rotation.y = s[1] * sin(t * 5.2 + 1.0) * 0.2 * bat
	corps.get_node("queue").rotation.x = sin(t * 0.8) * 0.12
