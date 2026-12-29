class_name Auvent extends Node3D
# Le Vieux Ptero : il protege trop. D'abord son souffle, que le lourd fait remonter ; puis son chagrin, qu'un oeuf-ballon allege ; enfin il ne reste qu'a sauter, sans ailes.
var m; var d: Dictionary; var id := "auvent"; var portee := 4.2
var corps: Node3D; var t := 0.0; var etat := "dort"; var chrono := 0.0; var coups := 0; var centre := Vector3.ZERO; var fini := false; var dit := false
var bouche: Node3D; var ruban: Ruban; var filantes: Array = []; var ombre: MeshInstance3D; var plume: Node3D; var siege: StaticBody3D; var de := Vector3.ZERO; var vers := Vector3.ZERO; var saut := 0.0; var duree := 1.0; var pas := 0.0; var compte := 0.0; var attend := 0.0; var essais := 0; var volait := false; var ouvert := 0.0; var nid: Node3D; var bruit := 0.0; var prises := 0; var touche_t := 0.0; var cap := 0.0
const SALLE := 15.5; const TROU := Vector3(32, 0, -42); const PILIER := Vector3(14, 10, -51); const ENTREE := Vector3(8, 5, -44); const CERCLE := 5.0
func _ready() -> void:
	centre = global_position; add_to_group("interactif"); add_to_group("cibles_vent"); corps = Modele.creer("auvent", 0.0, 0.035); add_child(corps); for n in corps.get_children(): n.set_meta("p", n.position)
	bouche = Node3D.new(); add_child(bouche); ruban = Ruban.creer(m, bouche, Color("#e9e2f2")); ruban.long_max = 14.0; ruban.large = 1.5; ruban.vif = false; bouche.add_child(ruban)
	for i in 3: var o := Modele.creer("plumecraie", 0.0, 0.03); o.top_level = true; o.scale = Vector3.ONE * 1.5; o.visible = false; add_child(o); filantes.append(o)
	plume = Modele.creer("plumecraie", 0.0, 0.03); plume.top_level = true; plume.scale = Vector3.ONE * 1.8; plume.visible = false; add_child(plume)
	ombre = MeshInstance3D.new(); ombre.top_level = true; var to := TorusMesh.new(); to.inner_radius = 0.95; to.outer_radius = 1.15; ombre.mesh = to; ombre.material_override = BulleBlanche.uni(Color("#ff4f8b")); ombre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ombre.visible = false; add_child(ombre)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var s := SphereMesh.new(); s.radius = 0.13; s.height = 0.26; s.radial_segments = 8; s.rings = 4; mm.mesh = s; mm.instance_count = 30; for i in 30: var a := i * TAU / 30.0; mm.set_instance_transform(i, Transform3D(Basis(), Vector3(sin(a) * CERCLE, 0.03, cos(a) * CERCLE)))
	var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.material_override = BulleBlanche.uni(Color("#fff3d6")); x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.top_level = true; add_child(x); x.global_position = centre
	nid = Modele.creer("nidpetit", 0.0, 0.03); nid.top_level = true; nid.scale = Vector3(3.0, 1.7, 3.0); add_child(nid); nid.global_position = PILIER
	siege = StaticBody3D.new(); siege.collision_layer = 0; siege.collision_mask = 0; siege.top_level = true; var c := CollisionShape3D.new(); c.shape = Mecanisme.cylindre(3.4, 0.6); siege.add_child(c); add_child(siege)
	fini = Etat.fait("auvent"); coups = 3 if fini else 0; _couleur(); _ailes(0.0); if fini: corps.visible = false   # il est dehors, sur le Grand Perchoir
func _couleur() -> void: # les pattes et la queue, puis le corps et les ailes, enfin la tete
	for n in corps.get_children(): var nom := str(n.name); Modele.param(n, "pale", 0.0 if coups >= 3 or (coups >= 1 and (nom.begins_with("jambe") or nom == "queue")) or (coups >= 2 and (nom == "corps" or nom.begins_with("aile") or nom.begins_with("grande"))) else 0.82)
func _ailes(o: float) -> void: ouvert = o; for q in ["G", "D"]: corps.get_node("grande" + q).visible = o > 0.5; corps.get_node("aile" + q).visible = o <= 0.5
func conseil() -> String:
	if etat == "retourne" or etat == "pose": return "Va poser ta main d'ocre sur lui"
	if etat == "aile": return "Pose la main sur son bec"
	if coups == 2: return "Saute. Sans ailes." if _sur_rocher() else "Monte sur le Rocher du Premier Saut"
	return ["Son souffle est trop fort ? Le lourd fait monter le vent", "Il ne bouge plus : rends léger ce qui est lourd"][mini(coups, 1)]
func invite() -> String: return "Poser la main d'ocre !" if etat in ["retourne", "pose"] else ("Poser la main sur son bec" if etat == "aile" else ("Écouter ce qu'il marmonne" if etat == "boude" else ""))
func agir(h: Heros) -> void:
	if etat == "boude": m.hud.parler("Auvent", ["Neuf cent nonante-huit, neuf cent nonante-neuf… Il en manque un.", "(Il ne bouge pas. Il est lourd, lourd. Mais pas de là où on croit.)"]); return
	if not etat in ["retourne", "pose", "aile"]: return
	dit = true; h.geste = 0.8; Sons.jouer("memoriser", global_position); coups += 1; _couleur(); for i in 5: m.eclaboussure(global_position + Vector3(randf_range(-1.4, 1.4), 1.0 + randf() * 2.0, randf_range(-1.4, 1.4)), [Color("#ff7a66"), Color("#ffe9cf")][i % 2])
	if coups == 1: _ailes(0.0); _bondir(PILIER + Vector3.UP * 0.35, 2.4, "boude"); m.hud.toast("« Trop haut. Trop près. Trop petit. Je ne regarde plus. » Il remonte dans son vieux nid.")
	elif coups == 2: _bondir(Vector3(25.5, centre.y, -37.2), 2.0, "bord"); attend = 0.0; Sons.musique("auvent_calme"); m.hud.toast("Il marche jusqu'au bord, à côté du Rocher du Premier Saut. Et il regarde le blanc.")
	else: _finir()
func _finir() -> void:
	fini = true; etat = "libre"; Etat.vie = Etat.vie_max; Etat.change.emit(); Etat.faire("auvent"); m.jeu.garder(); Sons.jouer("gagne", global_position); Sons.jouer("auvent_content", global_position); var h: Heros = m.heros; h.bloque = true
	var o := MeshInstance3D.new(); var q: MeshInstance3D = corps.get_node("coquille"); o.mesh = q.mesh; o.material_override = q.material_override; m.add_child(o); o.global_transform = q.global_transform; q.visible = false; var w := o.create_tween(); w.tween_property(o, "position", o.position + Vector3(0.8, -7.0, 0.8), 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); w.parallel().tween_property(o, "rotation:x", 5.0, 1.4); w.tween_callback(o.queue_free)
	m.hud.gain("Auvent a retrouvé ses couleurs !", "La vieille coquille est tombée toute seule."); m.plus_tard(2.4, func() -> void: m.boss_fini())
func _bondir(p: Vector3, s: float, apres: String) -> void: de = global_position; vers = p; saut = 0.0; duree = s; etat = "bond"; set_meta("apres", apres); ruban.vif = false; Sons.jouer("auvent_souffle", global_position, 0.5, 1.4)
# ------------------------------------------------------------ ce que le vent et l'oeuf-ballon voient de lui
func cible() -> Vector3: return PILIER + Vector3.UP * 0.6
func rayon_c() -> float: return 1.6
func prise() -> bool: return etat != "boude"
func dessus_ballon() -> float: return 3.6
func noue(_b: Node3D) -> void:
	if etat != "boude": return
	remove_from_group("accroches"); etat = "decolle"; chrono = 1.4; de = global_position; plume.visible = false; ombre.visible = false; Sons.jouer("auvent_compte", global_position, 1.0, 1.3); m.hud.toast("Le nid et le vieux décollent d'un mètre ! « D'habitude, c'est moi qui porte. »")
func denoue() -> void: pass
# ------------------------------------------------------------ le corps du combat
func _plat(p: Vector3) -> float: return Vector2(p.x - global_position.x, p.z - global_position.z).length()
func _du_centre(p: Vector3) -> float: return Vector2(p.x - centre.x, p.z - centre.z).length()
func _sur_rocher() -> bool: var p: Vector3 = m.heros.global_position; return p.x > 25.2 and absf(p.z - TROU.z) < 2.2 and p.y > centre.y - 0.6
func _dans_trou(p: Vector3) -> bool: return Vector2(p.x - TROU.x, p.z - TROU.z).length() < 9.0
func _face(p: Vector3, v: float) -> void: var q := p - global_position; if Vector2(q.x, q.z).length() > 0.3: cap = rotate_toward(cap, atan2(q.x, q.z), v)
func _physics_process(dt: float) -> void:
	t += dt; chrono -= dt; touche_t = maxf(0.0, touche_t - dt); var h: Heros = m.heros; var ph := h.global_position; var loin := _du_centre(ph)
	match etat:
		"dort":
			if not fini and loin < SALLE - 1.0: etat = "guette"; chrono = 1.2; Sons.musique("auvent"); Sons.jouer("auvent_compte", global_position); m.hud.toast("Auvent, le Vieux Ptéro ! Il garde le bord, et il ne laisse plus passer personne.")
		"guette":
			_face(ph, 2.2 * dt); if chrono <= 0.0 and loin < SALLE and not h.bloque: etat = "inspire"; chrono = 1.4; Sons.jouer("auvent_inspire", global_position)
		"inspire": # ventre rond ; il vise ou se trouve Ougo a cet instant
			if chrono > 0.35: _face(ph, 4.0 * dt)
			if chrono <= 0.0: etat = "souffle"; chrono = 2.6; Sons.jouer("auvent_souffle", global_position); ruban.vif = true; ruban.tracer(true)
		"souffle":
			_souffler(h)
			if etat == "souffle" and chrono <= 0.0: etat = "guette"; chrono = 1.6; ruban.vif = false
		"retourne": # ses ailes se sont retournees comme un parapluie
			cap += sin(t * 7.0) * dt * 0.6; if chrono <= 0.0: etat = "guette"; chrono = 1.4; _ailes(0.0); m.astuce("parapluie", "Ses ailes se sont remises à l'endroit. Il faudra recommencer.")
		"bond":
			saut = minf(1.0, saut + dt / duree); var k := smoothstep(0.0, 1.0, saut); global_position = de.lerp(vers, k) + Vector3.UP * sin(k * PI) * 2.6; _face(vers + (vers - de), 4.0 * dt); if saut >= 1.0: etat = str(get_meta("apres")); chrono = 2.0; compte = 0.0; m.poussiere(global_position); if etat == "boude": add_to_group("accroches"); Sons.musique("auvent_calme")
		"boude": _bouder(dt, h)
		"decolle": # il flotte, ouvre un oeil, puis l'autre, et le vent le pose tout doux
			var bas := Vector3(17.6, centre.y, -45.6); if chrono > 0.0: global_position.y = de.y + (1.4 - chrono) * 0.75
			else: var p := bas - global_position; global_position += p.limit_length(2.6 * dt); _face(ph, 2.0 * dt); if p.length() < 0.05: etat = "pose"; m.poussiere(global_position); m.hud.toast("Le vent l'a posé tout doux. Va lui poser la main."); for o in h.copies.duplicate(): if is_instance_valid(o) and o is ObjetFalaises and o.id == "oeufballon" and o.hote == self: o.eclater()
			nid.global_position = Vector3(PILIER.x, global_position.y - 0.35, PILIER.z) if chrono > 0.0 else nid.global_position.lerp(PILIER, dt)
		"pose": _face(ph, 2.0 * dt)
		"bord": _au_bord(dt, h)
		"aile": cap = -PI / 2.0; if h.plane == null and h.monture == null and _dans_trou(ph) and ph.y < -4.2 and not h.bloque: _rattraper(h)   # il glisse de l'aile : il le rattrape encore
	if coups < 2 and etat in ["guette", "inspire", "souffle", "boude", "bond"]: _garder(h)
	var v := Vector2(ph.x - global_position.x, ph.z - global_position.z); if etat in ["guette", "inspire", "souffle", "retourne", "pose", "bord"] and v.length() < 1.5 and absf(ph.y - global_position.y) < 2.4: v = v.normalized() if v.length() > 0.05 else Vector2(-1, 0); h.move_and_collide(Vector3(v.x, 0, v.y) * dt * 5.0)
	if loin > 23.0 and not fini and etat != "dort" and not h.bloque: _oublier()
	_volantes(dt, h); _posture(dt)
func _oublier() -> void:
	etat = "dort"; coups = 0; _couleur(); _ailes(0.0); ruban.vif = false; plume.visible = false; ombre.visible = false; ombre.scale = Vector3.ONE; siege.collision_layer = 0; remove_from_group("accroches"); global_position = centre; nid.global_position = PILIER; Sons.musique(m.d.musique); if dit: dit = false; m.hud.toast("Il s'est remis à compter depuis le début.")
func _souffler(h: Heros) -> void:
	if ruban.bute and ruban.quoi and is_instance_valid(ruban.quoi) and _plat(ruban.quoi.global_position) < CERCLE + 0.6 and chrono < 2.0:
		etat = "retourne"; chrono = 10.0; ruban.vif = false; _ailes(1.0); Sons.jouer("auvent_plonge", global_position, 0.8, 1.3); m.secousse(0.2); m.hud.toast("Son propre vent lui remonte sous les ailes : elles se retournent comme un parapluie !"); return
	if chrono < 1.9 and ruban.bute and ruban.quoi: m.astuce("auvent_loin", "Le vent remonte devant la pierre ! Plus près de lui, dans le rond de cailloux, il prendrait tout sous les ailes.")
	if h.plane and chrono < 2.2: pass
func _volantes(_dt: float, h: Heros) -> void: # trois plumes de craie filent dans son souffle ; derriere du lourd, elles montent
	for i in 3:
		var o: Node3D = filantes[i]; var s := (2.6 - chrono - 0.2 - i * 0.45) * 6.0; o.visible = etat == "souffle" and s > 0.0 and s < 17.0; if not o.visible: continue
		var a := ruban.axe if ruban.bute else 99.0; var av := minf(s, a); var y := 0.9 + maxf(0.0, s - a); o.global_position = ruban.pied + ruban.dir * av + ruban.cote * [0.0, 0.7, -0.7][i] + Vector3.UP * y; o.rotation = Vector3(0.0 if s < a else -PI / 2.0, cap, t * 9.0)
		var v := h.global_position + Vector3.UP * 0.8 - o.global_position; if touche_t <= 0.0 and s < a and Vector2(v.x, v.z).length() < 0.8 and absf(v.y) < 1.1: touche_t = 1.6; h.blesser(1, global_position)
func _garder(h: Heros) -> void: # trop pres, ou sur le Rocher : par la peau du cou
	if h.bloque: return
	var ph := h.global_position; var pres := etat != "boude" and etat != "bond" and _plat(ph) < 2.6 and absf(ph.y - global_position.y) < 3.0; if not pres and not (_sur_rocher() and not h.plane): return
	prises += 1; h.sortir_coquille(); h.monture = null; h.bloque = true; h.lacher(); h.poser_ptero(); h.velocity = Vector3.ZERO; Sons.jouer("auvent_compte", global_position, 1.0, 0.9); var w := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS); w.tween_property(m.jeu.hud, "voile", 1.0, 0.15); w.tween_callback(func() -> void: h.global_position = ENTREE + Vector3.UP * 0.1; h.velocity = Vector3.ZERO; h.corps.rotation.y = PI / 2.0); w.tween_property(m.jeu.hud, "voile", 0.0, 0.25); w.tween_callback(func() -> void: h.bloque = false; m.hud.toast("« Trop haut. Trop près. Trop petit. » Il a reposé Ougo à l'entrée."))
func _bouder(dt: float, h: Heros) -> void:
	var fond := atan2(PILIER.x - centre.x, PILIER.z - centre.z); cap = rotate_toward(cap, fond, 3.0 * dt); compte += dt; bruit -= dt; if bruit <= 0.0: bruit = 4.0; Sons.jouer("auvent_compte", global_position, 0.7)
	if compte > 15.0: m.astuce("coquille_a", "Il touche la coquille, sur sa tête. « C'est la sienne. Elle est encore chaude. Presque. »")
	if compte > 32.0: m.astuce("auvent_oeuf", "Il est lourd de chagrin. Et ce qui est lourd, tu sais le rendre léger…")
	var q := fmod(compte, 6.0); var ph := h.global_position   # une plume tombe ; son ombre la precede
	if q < dt and compte > 3.0 and _du_centre(ph) < SALLE and ph.y < centre.y + 3.0: ombre.visible = true; ombre.global_position = Vector3(ph.x, m.hauteur(ph.x, ph.z) + 0.08, ph.z); set_meta("frappe", false)
	if ombre.visible:
		plume.visible = q < 1.5; plume.global_position = ombre.global_position + Vector3.UP * maxf(0.1, 9.0 * (1.0 - q / 1.2)); plume.rotation = Vector3(sin(t * 5.0) * 0.5, t * 2.0, sin(t * 4.0) * 0.4)
		if q >= 1.2 and not get_meta("frappe", true): set_meta("frappe", true); m.poussiere(ombre.global_position); if touche_t <= 0.0 and Vector2(ph.x - ombre.global_position.x, ph.z - ombre.global_position.z).length() < 1.1 and ph.y < ombre.global_position.y + 1.6: touche_t = 1.6; h.blesser(1, ombre.global_position)
		if q >= 1.5: ombre.visible = false; plume.visible = false
func _au_bord(dt: float, h: Heros) -> void: # plus aucune attaque. Il ne reste qu'a sauter
	var ph := h.global_position; _face(Vector3(TROU.x + 1.0, 0, TROU.z) if not _sur_rocher() else ph, 1.6 * dt); attend = attend + dt if _sur_rocher() else attend
	if fmod(t, 3.0) < dt: plume.visible = true; set_meta("p0", t)
	if plume.visible: var q := fmod(t, 3.0) / 3.0; plume.global_position = Vector3(33.0 + sin(floorf(t / 3.0) * 2.4) * 2.6, centre.y - 1.0 - sin(q * PI) * 6.0, TROU.z + cos(floorf(t / 3.0) * 1.7) * 2.6); plume.rotation = Vector3(sin(t * 2.0) * 0.4, t, sin(t * 1.4) * 0.4)
	if attend > 3.0: m.astuce("sans_ailes", "Saute. Sans ailes.")
	if attend > 20.0: m.astuce("dessous", "« Je suis dessous. » L'ombre de ses ailes s'ouvre sur les nuages, juste sous le Rocher.")
	ombre.visible = attend > 20.0; if ombre.visible: ombre.global_position = Vector3(33.0, m.eau + 0.15, TROU.z); ombre.scale = Vector3.ONE * 3.0
	var vole: bool = h.plane != null and _dans_trou(ph) and not h.au_sol; if vole and not volait: essais += 1; m.hud.toast("Il te suit des yeux, et soupire. « Toi, tu as des ailes. »" if essais == 1 else "« Pose ton ptéroplume. »")
	volait = vole
	if h.plane == null and _dans_trou(ph) and ph.y < centre.y - 6.0 and not h.bloque: _rattraper(h)
func _rattraper(h: Heros) -> void: # il plonge. Comme mille fois
	etat = "plonge"; h.sortir_coquille(); h.monture = null; h.bloque = true; h.lacher(); ombre.visible = false; ombre.scale = Vector3.ONE; plume.visible = false; Sons.jouer("auvent_plonge", h.global_position); var w := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS); w.tween_property(m.jeu.hud, "voile", 1.0, 0.12); w.tween_callback(func() -> void: _creux(h)); w.tween_interval(0.35); w.tween_property(m.jeu.hud, "voile", 0.0, 0.5); w.tween_callback(func() -> void: h.bloque = false; etat = "aile"; Sons.jouer("auvent_content", global_position); m.hud.toast("Il t'a rattrapé."))
func _creux(h: Heros) -> void:
	_ailes(1.0); global_position = Vector3(33.6, -4.6, TROU.z - 0.6); cap = -PI / 2.0; siege.collision_layer = 1; siege.global_position = Vector3(33.4, -3.05, TROU.z + 2.0); h.global_position = Vector3(33.2, -2.7, TROU.z + 2.0); h.velocity = Vector3.ZERO; h.corps.rotation.y = PI
	var li := get_node_or_null("jour") as OmniLight3D; if li == null: li = OmniLight3D.new(); li.name = "jour"; add_child(li)
	li.light_color = Color("#ffdcb8"); li.light_energy = 1.6; li.omni_range = 11.0; li.top_level = true; li.global_position = Vector3(30.6, 1.6, TROU.z + 5.0)   # un peu de jour entre dans la fosse
	m.jeu.lacet = 0.0 if m.jeu.vr else -0.55; m.jeu.recul = 6.5   # vu de cote, nez contre bec ; le Rocher cacherait tout
	if m.jeu.vr: m.jeu.vr.cap = m.jeu.lacet; m.jeu.vr.recentrer()
func _posture(dt: float) -> void:
	var q := 1.0 - exp(-8.0 * dt); corps.rotation.y = cap; bouche.global_position = Vector3(global_position.x + sin(cap) * 0.9, global_position.y, global_position.z + cos(cap) * 0.9); bouche.rotation.y = cap
	var gros := 1.0 + (0.16 * clampf(1.0 - chrono / 1.4, 0.0, 1.0) if etat == "inspire" else 0.0); corps.get_node("corps").scale = corps.get_node("corps").scale.lerp(Vector3.ONE * gros * (1.0 + sin(t * 1.6) * 0.012), q)
	var veille := fini or etat in ["decolle", "pose", "aile", "bord", "libre", "retourne"]; corps.get_node("eveil").visible = veille; corps.get_node("dort").visible = not veille; var pique := 0.75 if etat == "boude" else (-0.25 if etat == "inspire" else (0.20 if etat in ["souffle", "bord"] else 0.0))
	for n in ["tete", "bec", "dort", "eveil", "coquille"]:
		var o: Node3D = corps.get_node(n); if n == "coquille" and fini: continue
		var cote: float = 1.15 if etat in ["aile", "libre"] and coups >= 2 and _plat(m.heros.global_position) < 4.0 else 0.0; o.rotation.y = lerpf(o.rotation.y, cote, q * 0.5)   # il regarde celui qu'il a rattrape
		if n == "bec": var pt: Vector3 = corps.get_node("tete").get_meta("p"); o.position = pt + (o.get_meta("p") - pt).rotated(Vector3.UP, o.rotation.y)
		o.rotation.x = lerpf(o.rotation.x, pique + (0.28 if n == "bec" and etat in ["souffle", "aile", "libre"] else 0.0), q); o.rotation.z = sin(t * 0.8) * 0.04
	corps.get_node("queue").rotation.y = sin(t * 0.9) * 0.12; var bat := sin(t * (9.0 if etat == "retourne" else 1.4)) * (0.16 if etat == "retourne" else 0.03)
	for s in [["G", 1.0], ["D", -1.0]]: var g: Node3D = corps.get_node("grande" + s[0]); g.rotation.z = lerpf(g.rotation.z, s[1] * ((0.95 if etat == "retourne" else (-0.10 if etat in ["aile", "plonge"] else 0.1)) + bat), q); corps.get_node("aile" + s[0]).rotation.z = s[1] * maxf(0.0, sin(t * 1.1)) * 0.03
	var marche := etat == "bond"; for s in [["G", 0.0], ["D", PI]]: corps.get_node("jambe" + s[0]).rotation.x = sin(t * 9.0 + s[1]) * 0.5 if marche else 0.0
