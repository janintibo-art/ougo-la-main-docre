class_name Blanc extends Node3D
# Le Blanc ne mange pas le monde : il l'efface pour ne pas etre quitte. Il raconte des dessins partis, Ougo les refait. Puis il lui prete sa main.
# Trois tours : une forme qu'on voit, deux souvenirs au sol, trois souvenirs dont deux en hauteur. Entre-temps, il soupire, et son soupir efface les copies.
const TOURS := [[0], [1, 2], [3, 4, 5]]
const DESSINS := [   # empreinte, place, floue, ce qu'il en dit
	["bloc", Vector3(0, 0, 4.5), false, "Le tout premier était carré. Avec une petite main dessus. Il est parti."],
	["champilampe", Vector3(-6.5, 0, -2.0), true, "Celui-là éclairait la nuit. On aurait dit un champignon qui rougit."],
	["coquille", Vector3(6.5, 0, -2.0), true, "On pouvait se blottir dedans. Personne ne savait qu'on était là."],
	["graine", Vector3(0, 0, 8.0), true, "On montait dessus, et on montait encore. Elle poussait d'un coup."],
	["nuagedodu", Vector3(-9, 2.8, 4), true, "Il portait les amis. Tout seul, il s'ennuyait."],
	["grenouille", Vector3(9, 2.8, 4), true, "Elle lançait tout très loin. Même les pierres. Surtout les pierres."]]
var m; var d: Dictionary; var id := "blanc"; var t := 0.0; var fini := false; var corps: Node3D; var poses: Array = []; var onde := -1.0; var soupir := 8.0; var etat := "dort"; var anneau: MeshInstance3D; var main_: Node3D; var dit := -1; var regard := 0.0; var pose_finale := 0.0
func fait_(i: int) -> bool: return Etat.fait("bl_des_%d" % (i + 1))
func combien() -> int: return range(6).filter(fait_).size()
func tour() -> int:
	for k in 3: if not TOURS[k].all(fait_): return k
	return 3
func _ready() -> void:
	fini = Etat.fait("blanc"); corps = Modele.creer("blanc", 0.0, 0.05); corps.position = Vector3(0, 0, -11.0); add_child(corps); Modele.param(corps, "vif", 1.0)
	var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; var c := CollisionShape3D.new(); c.shape = Mecanisme.cylindre(2.7, 7.0); c.position.y = 3.5; b.add_child(c); b.position = corps.position; add_child(b)
	anneau = MeshInstance3D.new(); var to := TorusMesh.new(); to.inner_radius = 0.955; to.outer_radius = 1.0; to.rings = 48; to.ring_segments = 6; anneau.mesh = to; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color("#8f86c8"); anneau.material_override = mt; anneau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; anneau.visible = false; anneau.position = corps.position + Vector3.UP * 0.35; add_child(anneau)
	for i in 6: if fait_(i): _poser(i)
	if fini: _empreinte()
	elif tour() < 3:
		for i in TOURS[tour()]: if not fait_(i): _poser(i)
	else: _tendre()
	_humeur()
func _humeur() -> void: corps.get_node("triste").visible = not fini; corps.get_node("sourit").visible = fini
func _poser(i: int) -> void:
	var q: Array = DESSINS[i]; var x := MecaPapier.new(); x.m = m; x.d = {"g": "pointille", "id": "bl_des_%d" % (i + 1), "e": q[0], "flou": q[2], "r": 1.6, "txt": [q[3]], "a": 0.0}; x.position = position + q[1]; m.add_child.call_deferred(x)
func _empreinte() -> void: # la premiere main du Blanc, au milieu de la page
	main_ = Modele.creer("grandemain"); main_.position = Vector3(0, 0.05, -4.0); main_.rotation.y = PI; add_child(main_); Modele.param(main_, "vif", 1.0); Modele.param(main_, "couleur", Color("#d8431f"))
func _tendre() -> void:
	etat = "main"; var x := MecaPapier.new(); x.m = m; x.d = {"g": "mainblanche", "id": "bl_main", "a": 0.0}; x.position = position + Vector3(0, 0, -5.4); m.add_child.call_deferred(x)
func conseil() -> String:
	if tour() >= 3: return "Prête ta main au Blanc"
	return "Écoute le Blanc, et refais ses dessins (%d sur 6)" % combien()
func _physics_process(dt: float) -> void:
	t += dt; var h: Heros = m.heros; var r := h.global_position - global_position; var pres := Vector2(r.x, r.z).length() < 17.5
	corps.scale = Vector3(1.0, 1.0 + sin(t * 1.1) * 0.012 + (0.05 if onde < 0.0 and soupir < 1.2 and etat == "ecoute" else 0.0), 1.0); regard = lerp_angle(regard, clampf(atan2(r.x, r.z + 11.0), -0.6, 0.6) if pres else 0.0, minf(1.0, dt * 2.0)); corps.rotation.y = regard; corps.get_node("main").rotation.x = sin(t * 0.9) * 0.05 - (0.10 if etat == "main" else 0.0)
	if fini: return
	if etat == "dort" and pres and h.au_sol: etat = "parle"; Sons.musique("blanc"); m.hud.parler("Le Blanc", ["N'approche pas. Si tu dessines, tu partiras. Ils partent tous.", "Je m'en souviens, pourtant. De chacun."], _raconter); return
	if etat == "ecoute":
		if tour() != dit: # tout le tour est fini
			Sons.jouer("resolu", h.global_position); soupir = 9.0; onde = -1.0; anneau.visible = false
			if tour() >= 3: etat = "parle"; m.hud.parler("Le Blanc", ["Ils sont tous là. J'ai soufflé, et ils sont restés.", "Moi aussi, j'aimerais… Non. Je n'ai jamais fait de dessin. Je ne sais pas comment on commence.", "Tu me montres ?"], func() -> void: _tendre()); return
			for i in TOURS[tour()]: _poser(i)
			etat = "parle"; m.plus_tard(0.6, _raconter); return
		if pres: _soupirer(dt, h)
func _raconter() -> void:
	dit = tour(); var l: Array = []
	for i in TOURS[dit]: if not fait_(i): l.append(DESSINS[i][3])
	m.hud.parler("Le Blanc", l, func() -> void: etat = "ecoute"; soupir = 9.0)
func _soupirer(dt: float, h: Heros) -> void:
	if onde < 0.0:
		soupir -= dt; if soupir <= 0.0: onde = 3.0; anneau.visible = true; Sons.jouer("blanc_soupir", corps.global_position + Vector3.UP * 4.0); m.astuce("soupir", "Il soupire ! Son souffle efface tout ce qui n'est pas dans un pointillé.")
		return
	var avant_ := onde; onde += dt * 9.0; anneau.scale = Vector3(onde, 2.0, onde); var c0 := corps.global_position
	for c in h.copies.duplicate():
		if is_instance_valid(c) and not c.mort and c.id != "luciole":
			var l := Vector2(c.global_position.x - c0.x, c.global_position.z - c0.z).length(); if l <= onde: h.copies.erase(c); if h.lie == c: h.lacher()
			if l <= onde: c.effacer()
	var v := h.global_position - c0; v.y = 0.0
	if v.length() <= onde and v.length() > avant_ and h.global_position.y - global_position.y < 1.0: h.velocity += v.normalized() * 5.0 + Vector3.UP * 2.0
	if onde > 30.0: onde = -1.0; anneau.visible = false; soupir = 9.0
func donner_main(h: Heros) -> void:
	if fini: return
	fini = true; etat = "fini"; h.geste = 1.4; _humeur(); Etat.vie = Etat.vie_max; Etat.faire("blanc"); Etat.change.emit(); m.jeu.garder(); _empreinte(); Modele.pop(main_, 0.05, 0.9); Sons.jouer("gagne", h.global_position); m.secousse(0.4)
	for k in 6: m.eclaboussure(global_position + Vector3(cos(k * 1.05) * 6.0, 1.5, sin(k * 1.05) * 6.0), [Color("#ff6f61"), Color("#ffd34f"), Color("#5fd08a"), Color("#35b8e0"), Color("#b07ae0"), Color("#ff8fa8")][k], 40)
	m.hud.gain("Le Blanc a posé sa première main !", "Et la couleur s'en va partout."); m.plus_tard(2.8, func() -> void: m.boss_fini())
