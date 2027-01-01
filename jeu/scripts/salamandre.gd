class_name Salamandre extends CharacterBody3D
# La Grande Salamandre : elle nage dans son bassin et crache des bulles de Blanc. Quand l'eau baisse, elle s'echoue : Ougo descend la peindre.
var m; var d: Dictionary; var id := "salamandre"; var portee := 3.6
var corps: Node3D; var t := 0.0; var etat := "dort"; var chrono := 0.0; var coups := 0; var centre := Vector3.ZERO; var fini := false; var etoiles: Node3D; var angle := 0.0; var pas := 0.0; var salve := 0; var shell: Mecanisme; var dit := false
const RAYON := 5.2; const RIVE := 12.8
func _ready() -> void:
	collision_layer = 8; collision_mask = 0; centre = global_position; add_to_group("interactif"); fini = Etat.fait("salamandre"); coups = 3 if fini else 0
	var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = 1.0; c.shape = s; c.position.y = 0.9; add_child(c)
	corps = Modele.creer("salamandre", 0.0, 0.03); add_child(corps); _couleur(); for n in corps.get_children(): n.set_meta("p", n.position)
	etoiles = Node3D.new(); add_child(etoiles); etoiles.position.y = 2.9; etoiles.visible = false
	for i in 5: var o := Modele.creer("main", 0.0, 0.02); o.scale = Vector3.ONE * 0.35; Modele.param(o, "couleur", Color("#ffcf3a")); o.position = Vector3(cos(i * 1.257), 0, sin(i * 1.257)) * 1.1; etoiles.add_child(o)
	_placer(0.0)
func _couleur() -> void: Modele.param(corps, "pale", 1.0 - coups / 3.0); Modele.param(corps, "allume", 0.10 * coups)
func _fond() -> float: return maxf(m.eau - 0.72, m.hauteur(global_position.x, global_position.z))
func _placer(_dt: float) -> void: var p := centre + Vector3(sin(angle), 0, cos(angle)) * RAYON; global_position = Vector3(p.x, 0, p.z); global_position.y = _fond()
func invite() -> String: return "Poser la main d'ocre !" if etat == "echouee" else ("Caresser la Salamandre" if fini else "")
func agir(h: Heros) -> void:
	if fini: Sons.jouer("croa", global_position, 1.0, 0.5); m.eclaboussure(global_position + Vector3.UP * 2.5, Color("#ff7aa0")); return
	if etat != "echouee": return
	coups += 1; dit = true; h.geste = 0.8; Sons.jouer("memoriser", global_position); for i in 4: m.eclaboussure(global_position + Vector3(randf_range(-1, 1), 1.2 + randf(), randf_range(-1, 1)))
	_couleur(); etoiles.visible = false; if shell: shell.fini = true; shell = null
	if coups >= 3: fini = true; etat = "libre"; m.penombre = 0.0; Etat.faire("salamandre"); m.jeu.garder(); Sons.jouer("gagne", global_position); m.boss_fini()
	else: etat = "fouette"; chrono = 0.5; Sons.jouer("boss", global_position, 0.8, 1.3)
func souffle(x: Mecanisme) -> void: # une ammonite de l'arene vient de sonner
	if etat in ["dort", "libre", "echouee"]: return
	shell = x; m.maree(true); etat = "surprise"; m.hud.toast("L'eau baisse ! Descends vite dans le bassin.")
func _physics_process(dt: float) -> void:
	t += dt; chrono -= dt; var h: Heros = m.heros; var vers := h.global_position - global_position; vers.y = 0; var loin := Vector2(h.global_position.x - centre.x, h.global_position.z - centre.z).length(); var nage := 0.0
	match etat:
		"dort":
			if not fini and loin < 15.5: etat = "nage"; chrono = 2.5; Sons.jouer("boss", global_position, 1.0, 1.25); Sons.musique("salamandre"); m.hud.toast("La Salamandre est toute blanche ! Dans l'eau, impossible de l'attraper…"); if m.basse: _remonter(h)
		"nage":
			nage = 1.0; angle += dt * (0.55 + 0.14 * coups); _placer(dt); corps.rotation.y = lerp_angle(corps.rotation.y, angle + PI / 2, dt * 5.0)
			if chrono <= 0.0 and loin < 16.6: etat = "vise"; chrono = 0.9; Sons.jouer("croa", global_position, 1.0, 0.6)
		"vise":
			corps.rotation.y = lerp_angle(corps.rotation.y, atan2(vers.x, vers.z), dt * 7.0); corps.get_node("tete").rotation.x = lerpf(corps.get_node("tete").rotation.x, -0.5, dt * 6.0)
			if chrono <= 0.0: _cracher(h); etat = "crache"; chrono = 0.6
		"crache": corps.get_node("tete").rotation.x = lerpf(corps.get_node("tete").rotation.x, 0.3, dt * 12.0); if chrono <= 0.0: etat = "nage"; chrono = 3.0 - coups * 0.5
		"surprise": nage = 2.0; if absf(m.eau - float(m.d.eau_basse)) < 0.05: etat = "echouee"; chrono = 9.0; etoiles.visible = true; Sons.jouer("plouf", global_position)
		"echouee":
			etoiles.rotation.y = t * 3.0; corps.rotation.z = sin(t * 9.0) * 0.10
			if chrono <= 0.0: etat = "nage"; chrono = 2.5; etoiles.visible = false; _remonter(h)
		"fouette":
			corps.rotation.y += dt * 11.0
			if chrono <= 0.0: etat = "nage"; chrono = 2.5; _remonter(h); m.penombre = 0.8; m.hud.toast("Il fait noir : les ammonites dorment. Approche une lumière d'une autre coquille.")
	if etat != "echouee": corps.rotation.z = lerpf(corps.rotation.z, 0.0, dt * 5.0)
	if not fini and etat != "dort" and loin > 21.0: etat = "dort"; coups = 0; _couleur(); m.penombre = 0.0; m.maree_vite(false); etoiles.visible = false; Sons.musique(m.d.musique); for x in m.get_children(): if x is Mecanisme and x.d.has("arene"): x.fini = false
	if not fini and etat == "dort" and loin > 21.0 and dit: dit = false; m.hud.toast("La Salamandre replonge et reblanchit. Il faudra recommencer.")
	global_position.y = lerpf(global_position.y, _fond() + (sin(t * 2.0) * 0.05 if nage > 0.0 else 0.0), minf(1.0, dt * 8.0)); pas += dt * (3.0 + nage * 3.0)
	for n in corps.get_children():
		if n.name == "queueA": n.rotation.y = sin(pas) * 0.28
		elif n.name == "queueB": n.rotation.y = sin(pas - 0.8) * 0.5; n.position = n.get_meta("p") + Vector3(-sin(pas) * 0.38, 0, 0)
		elif n.name.begins_with("jambe"): n.rotation.x = sin(pas * 1.3 + (0.0 if n.name in ["jambeAG", "jambeRD"] else PI)) * (0.5 if nage > 0.0 or etat == "echouee" else 0.08)
		elif n.name == "tete" and etat in ["nage", "libre", "echouee"]: n.rotation.x = lerpf(n.rotation.x, 0.0, dt * 4.0)
func _remonter(h: Heros) -> void: # l'eau revient d'un coup ; celui qui est dans le bassin est rejete sur la rive
	m.maree(false); var v := h.global_position - centre; v.y = 0
	if v.length() < 10.6: v = v.normalized() if v.length() > 0.3 else Vector3.BACK; var c := centre + v * RIVE; c.y = m.hauteur(c.x, c.z) + 0.1; h.lacher(); h.projeter(c, 1.0); h.sur = c; Sons.jouer("plouf", h.global_position)
func _cracher(h: Heros) -> void:
	Sons.jouer("crache", global_position); var bouche := global_position + Vector3.UP * 1.5 + Vector3(sin(corps.rotation.y), 0, cos(corps.rotation.y)) * 2.8; var n: int = [1, 3, 5][coups]
	for i in n:
		var b := BulleBlanche.new(); b.m = m; var c := h.global_position + (Vector3.ZERO if i == 0 else Vector3(cos(i * TAU / (n - 1.0) + t), 0, sin(i * TAU / (n - 1.0) + t)) * 3.4); m.add_child(b); b.tirer(bouche, c, 1.15 + 0.06 * i)
