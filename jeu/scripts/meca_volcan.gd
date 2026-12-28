class_name MecaVolcan extends MecaToundra
# Les choses du Volcan : Pattes a reveiller, bouchons de basalte, buissons a piments, flammes, couvercles et fuites, voiles de vapeur, chatieres, chatons de braise.
const TRUCS := ["patte", "bouchon", "pimentier", "flamme", "couvercle", "fuite", "chatiere", "chaton", "panierchats", "voile", "chute", "cuve", "arcade", "frontchat", "bulle", "cheminee"]
var jet: Vapeur; var anneaux: MultiMeshInstance3D; var phase := 0; var leve := 0.0; var visee := 0.0; var joints := -1; var ronron := 0.0; var tas: Array = []

func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0)
	match g:
		"patte":
			corps = Modele.creer("pattechat", 0.0, 0.03); add_child(corps); _solide(cylindre(1.15, 3.4), 1.7); add_to_group("interactif"); portee = 3.3; actif = Etat.fait(id); _lum(Color(d.c).lerp(Color.WHITE, 0.25), 2.6, 16.0); k = 1.0 if actif else 0.0
			anneaux = MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Modele.maillage("nuage"); mm.instance_count = 18; for i in 18: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (3.0 + 0.7 * sin(i * 2.4))), Vector3(cos(i * TAU / 18.0), 0.04 * sin(i * 1.7), sin(i * TAU / 18.0)) * 4.2))
			anneaux.multimesh = mm; anneaux.material_override = Modele.mat(0.0, 0.35, 0.03); anneaux.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; anneaux.set_instance_shader_parameter("couleur", Color(d.c).lerp(Color.WHITE, 0.15)); add_child(anneaux); anneaux.position.y = float(d.get("ciel", 24.0)); _rose()
		"bouchon":
			add_to_group("boumables"); if d.has("perche"): corps = Modele.creer("bouchonrond", 0.0, 0.025); add_child(corps); corps.position.y = d.perche; _solide(boite(Vector3(2.2, 2.0, 0.6)), d.perche)
			else: corps = Modele.creer("bouchon", 0.0, 0.025); add_child(corps); _solide(boite(Vector3(4.2, 14, 1.2)), 6.5)
			if Etat.fait(id): queue_free()
		"pimentier": corps = Modele.creer("pimentier"); add_child(corps); _solide(cylindre(0.6, 1.3), 0.65); add_to_group("appats")
		"flamme": corps = Modele.creer("languefeu"); add_child(corps); add_to_group("chaud"); if Etat.finesse == 2: _lum(Color("#ff9a4a"), 0.8, 6.0)
		"couvercle":
			corps = Modele.creer("couvercle"); add_child(corps); add_child(Modele.creer("bouche")); _solide(cylindre(1.3, 0.3), 0.15, 1 | 4); coll.set_meta("mou", true); jet = Vapeur.creer(22, 0.85); jet.gros = 1.5; jet.vite = 5.0; add_child(jet); reste = 2.4; id = d.get("id", "couvercle")
		"fuite": corps = Modele.creer("fuite"); add_child(corps); jet = Vapeur.creer(7, 0.16); jet.gros = 0.55; add_child(jet)
		"chatiere":
			corps = Modele.creer("chatiere", 0.0, 0.02); add_child(corps); _solide(boite(Vector3(5.4, 9.05, 1.0)), 5.475)
			for x: float in [-2.1, 2.1]: _solide(boite(Vector3(1.2, 1.4, 1.0)), 0.3); coll.position.x = x
		"chaton": corps = Modele.creer("chaton"); add_child(corps); add_to_group("interactif"); portee = 1.7; if Etat.fait(id): queue_free()
		"panierchats": corps = Modele.creer("panierchat"); add_child(corps); _solide(cylindre(1.45, 0.45), 0.2)
		"voile": jet = Vapeur.creer(int(d.l * 3.6), 0.3, d.l); jet.gros = 1.25; jet.vite = 4.0; jet.haut = 7.0; add_child(jet); _solide(boite(Vector3(d.l, 11, 0.5)), 4.0, 16)
		"chute": corps = Modele.creer("piment"); add_child(corps); corps.visible = false; t = 0.0
		"cuve": corps = Modele.creer("cuve"); add_child(corps); _solide(cylindre(1.9, 0.75), 0.375); jet = Vapeur.creer(10, 1.2); jet.position.y = 0.6; add_child(jet)
		"arcade": corps = Modele.creer("arcade", 0.0, 0.025); add_child(corps); _maille("arcade", corps.get_node("tablier"))
		"cheminee": corps = Modele.creer("cheminee", 0.0, 0.03); add_child(corps); _solide(cylindre(1.6, 9.0), 4.5); jet = Vapeur.creer(12, 0.7); jet.gros = 1.6; jet.position.y = 8.8; add_child(jet)
		"frontchat": corps = Modele.creer("frontchat", 0.0, 0.06); add_child(corps); _maille("frontchat", corps.get_node("front")); for n in corps.get_children(): n.set_meta("p", n.position)
		"bulle": corps = MeshInstance3D.new(); corps.mesh = Modele.maillage("nuage"); corps.material_override = Modele.mat(0.0, 0.3, 0.03); corps.top_level = true; add_child(corps); corps.visible = false; corps.set_instance_shader_parameter("couleur", Color("#ff9ab4"))

func _rose() -> void: # k = 0 : patte froide ; 1 : elle ronronne
	Modele.param(corps, "pale", 0.55 * (1.0 - k)); Modele.param(corps.get_node("coussinets"), "pale", 0.0); Modele.param(corps.get_node("coussinets"), "couleur", Color("#e9e4f2").lerp(Color(d.c), k)); Modele.param(corps.get_node("coussinets"), "allume", 0.4 * k); lumiere.visible = k > 0.02; lumiere.light_energy = 1.7 * k; anneaux.visible = k > 0.02; anneaux.scale = Vector3.ONE * maxf(k, 0.02)
static func eveillees() -> int: return int(Etat.fait("patte_o")) + int(Etat.fait("patte_e")) + int(Etat.fait("patte_s"))
static func chatons() -> int:
	var n := 0; for i in 5: n += int(Etat.fait("chaton_%d" % (i + 1)))
	return n
func invite() -> String:
	match g:
		"patte": return "" if actif else "Poser la main contre la patte"
		"chaton": return "" if fini else "Le caresser"
	return ""
func agir(h: Heros) -> void:
	match g:
		"patte":
			actif = true; Etat.faire(id); h.geste = 1.0; Sons.jouer("pattechat", global_position); m.secousse(0.3)
			for i in 6: m.eclaboussure(global_position + Vector3(randf_range(-2, 2), randf_range(1, 4), randf_range(-2, 2)), Color(d.c))
			create_tween().tween_method(func(x: float) -> void: k = x; _rose(), 0.0, 1.0, 1.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			var n := 0; for b in m.d.buts: n += int(Etat.fait(b[0]))
			m.hud.gain("Une Patte de Ronron se réchauffe !", ("Le sol ronronne plus fort. Il en reste %d." % (m.d.buts.size() - n)) if n < m.d.buts.size() else m.d.buts_finis); m.jeu.garder()
		"chaton":
			fini = true; Etat.faire(id); h.geste = 0.6; Sons.jouer("chaton", global_position); m.eclaboussure(global_position + Vector3.UP * 0.3, Color("#ffb04a"), 10); m.hud.toast("Prrr ! Un chaton de braise rentre dormir au village. (%d sur 5)" % chatons()); m.jeu.garder()
			var w := create_tween(); w.tween_property(corps, "position:y", 0.9, 0.18).set_ease(Tween.EASE_OUT); w.tween_property(corps, "scale", Vector3.ONE * 0.02, 0.25); w.tween_callback(queue_free)

# ------------------------------------------------------------ bouchons : seul un BOUM les casse
func loin(p: Vector3) -> float: # distance au bouchon
	var r := (p - global_position).rotated(Vector3.UP, -rotation.y); var haut: float = d.get("perche", -1.0)
	return Vector3(maxf(absf(r.x) - (1.1 if haut > 0.0 else 2.1), 0.0), maxf(absf(r.y - haut) - 1.0, 0.0) if haut > 0.0 else maxf(-r.y, 0.0), maxf(absf(r.z) - 0.6, 0.0)).length()
func sauter() -> void:
	if fini or coll.collision_layer == 0: return
	coll.collision_layer = 0; corps.visible = false; Sons.jouer("casse", global_position); var y: float = d.get("perche", 1.6); for i in 6: m.eclaboussure(global_position + global_basis.x * randf_range(-1.6, 1.6) + Vector3.UP * (y + randf_range(-1.0, 1.4)), [Color("#8a6a94"), m.goutte][i % 2])
	m.etats[id] = true
	if d.get("repousse", false): reste = 4.0; return
	fini = true; Etat.faire(id); m.plus_tard(0.5, func() -> void: Sons.jouer("resolu", global_position); queue_free())

# ------------------------------------------------------------ le buisson a piments
func sent_bon() -> bool: return reste <= 0.0
func manger() -> void: reste = 4.0; corps.get_node("piments").visible = false; m.eclaboussure(global_position + Vector3.UP * 0.9, Color("#ff5a3a"), 8)

# ------------------------------------------------------------ le couvercle : plus il y a de fuites bouchees, plus il monte
func _porte_dessus(y: float) -> Array:
	var l: Array = []; var h: Heros = m.heros; if h.monture == null and h.au_sol and _la(h.global_position, y): l.append(h)
	for o in h.copies: if is_instance_valid(o) and (o is Objet or o is Bete) and not o.mort and o.get("id") not in ["luciole", "ptero", "chouette"] and _la(o.global_position, y): l.append(o)
	return l
func _la(p: Vector3, y: float) -> bool: var v := p - global_position; return absf(v.y - y) < 0.3 and Vector2(v.x, v.z).length() < 1.5
func _monter(dt: float) -> void:
	var hauts: Array = d.hauts; var n := 0; for f in d.get("fuites", []): n += int(m.est_actif(f))
	if Etat.fait(d.get("fini", "")): n = hauts.size() - 1
	if n != joints: if joints >= 0: Sons.jouer("resolu" if n > joints else "siffle", global_position, 0.7); m.hud.toast("Le couvercle prend de la force !" if n > joints else "Le souffle s'échappe par une fuite…")
	joints = n; var y0 := leve
	match phase:
		0:
			var part := reste <= 0.0; if d.has("vif") and not Etat.fait(d.get("fini", "")): part = m.etats.get(d.vif, false)
			if reste < 0.8 and part == false and not d.has("vif"): corps.rotation.z = sin(t * 40.0) * 0.012
			if part: phase = 1; visee = hauts[mini(n, hauts.size() - 1)]; Sons.jouer("geyser", global_position)
		1: leve = minf(visee, leve + 3.0 * dt); if leve >= visee: phase = 2; reste = 1.6
		2: if reste <= 0.0: phase = 3
		3:
			var q: Vector3 = m.heros.global_position - global_position; var bas := minf(leve, q.y + 1.36) if q.y < leve - 1.0 and Vector2(q.x, q.z).length() < 1.7 else 0.0   # Ougo est dessous : il attend au-dessus de sa tete
			leve = maxf(bas, leve - 4.0 * dt); if leve <= 0.0: phase = 0; reste = 2.4; Sons.jouer("dalle", global_position, 0.6)
	var dep := leve - y0
	if dep != 0.0:
		var l := _porte_dessus(0.3 + y0); if dep > 0.0 and m.heros in l and m.heros.test_move(m.heros.global_transform, Vector3.UP * (dep + 0.04)): leve = y0; dep = 0.0
		for x in l: x.global_position.y += dep; if x == m.heros: x.velocity.y = 0.0; x.porte = 0.2
	coll.position.y = leve; corps.position.y = leve; jet.haut = leve
	if phase == 2: corps.position.y += sin(t * 22.0) * 0.015

func _physics_process(dt: float) -> void:
	t += dt; reste = maxf(0.0, reste - dt); var h: Heros = m.heros
	match g:
		"patte": if anneaux.visible: anneaux.rotation.y = t * 0.12; anneaux.position.y = float(d.get("ciel", 24.0)) + sin(t * 0.7) * 0.4
		"bouchon": if not fini and coll.collision_layer == 0 and reste <= 0.0: coll.collision_layer = 1; corps.visible = true; m.etats[id] = false; Modele.pop(corps, 0.6); Sons.jouer("dalle", global_position)
		"pimentier":
			corps.get_node("piments").rotation.z = sin(t * 1.7) * 0.04; if reste <= 0.0 and not corps.get_node("piments").visible: corps.get_node("piments").visible = true; Modele.pop(corps.get_node("piments"), 0.3)
		"flamme": var f: Node3D = corps.get_node("flamme"); f.scale = Vector3(1.0 + sin(t * 13.0) * 0.07, 1.0 + sin(t * 9.0) * 0.16, 1.0 + cos(t * 11.0) * 0.07); f.rotation.y = t * 1.3
		"couvercle": _monter(dt)
		"fuite":
			var ok: bool = Etat.fait(d.get("fini", "")); if not ok: for o in get_tree().get_nodes_in_group("poids"): var v: Vector3 = o.global_position - global_position; if absf(v.y) < 1.3 and Vector2(v.x, v.z).length() < 1.2: ok = true; break
			if ok != actif: actif = ok; m.etats[id] = ok
			jet.haut = 0.0 if ok else 1.7 + sin(t * 7.0) * 0.15; corps.scale = Vector3.ONE * (1.0 if ok else 1.0 + 0.05 * sin(t * 25.0))
			if not ok and reste <= 0.0 and h.global_position.distance_to(global_position) < 14.0: reste = 2.6; Sons.jouer("siffle", global_position, 0.5)
		"chaton":
			if fini: return
			if d.has("sur"): for o in get_tree().get_nodes_in_group("levables"): global_position = o.global_position + Vector3.UP * 1.2; break
			var v := h.global_position - global_position; ronron -= dt; corps.get_node("queue").rotation.z = sin(t * 2.2) * 0.35; corps.get_node("flammeq").rotation.z = corps.get_node("queue").rotation.z; corps.get_node("tete").rotation.z = sin(t * 0.8) * 0.15
			if v.length() < 11.0 and ronron <= 0.0: ronron = 2.4; Sons.jouer("ronron", global_position, 0.7, 1.7)
			if v.length() < 6.0: rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), dt * 4.0)
		"panierchats":
			while tas.size() < chatons(): var o := Modele.creer("chaton"); add_child(o); var a := tas.size() * 1.257; o.position = Vector3(cos(a) * 0.75, 0.30, sin(a) * 0.75); o.rotation.y = -a; tas.append(o)
			for i in tas.size(): tas[i].scale = Vector3.ONE * (0.95 + 0.04 * sin(t * 2.0 + i)); tas[i].get_node("tete").rotation.x = 0.35
		"voile":
			var ouvert: bool = d.has("cond") and (_conditions() or Etat.fait(d.get("libre", ""))); if ouvert and not fini: fini = true; coll.collision_layer = 0; if t < 0.2: jet.haut = 0.0   # une fois ouvert, il le reste
			jet.haut = move_toward(jet.haut, 0.0 if fini else 7.0, dt * 6.0); var r: Vector3 = (h.global_position - global_position).rotated(Vector3.UP, -rotation.y)
			if not fini and reste <= 0.0 and absf(r.z) < 0.95 and absf(r.x) < d.l / 2.0 and r.y < 8.0 and r.y > -1.0: reste = 8.0; Sons.jouer("siffle", h.global_position); m.hud.toast(d.get("dit", "Trop chaud ! Le voile de vapeur arrête Ougo. Un piment, lui, passerait."))
			if not fini: for o in h.copies: if is_instance_valid(o) and o is ObjetVolcan and o.id == "piment" and o.meche > 0.0 and _dans_vapeur(o.global_position): o.eteindre(); m.hud.toast("Pschitt ! La vapeur a mouillé la flamme du piment.")
		"chute": # un piment sauvage tombe dans la lave : on voit la regle avant de la lire
			var q := fmod(t, 8.0); corps.visible = q < 1.2; corps.position = Vector3(0, float(d.haut) - 11.0 * q * q * 0.5, 0); corps.rotation.x = q * 5.0
			if corps.visible and global_position.y + corps.position.y < m.eau: t += 1.2 - q + 0.001; corps.visible = false; Boum.image(m, Vector3(global_position.x, m.eau + 0.3, global_position.z), 0.55)
		"cuve": var chaud: bool = Etat.fait("ronron"); jet.haut = 1.8 if chaud else 0.0; if chaud != actif or reste == 0.0 and k == 0.0: k = 1.0; actif = chaud; Modele.param(corps.get_node("eau"), "couleur", Color("#ffb3c4") if chaud else Color("#8fd0f0"))
		"cheminee": jet.haut = 5.0 if m.est_actif(d.get("bouchon", "")) else 0.0
		"frontchat": _tete(dt)
		"bulle": _couler(dt)
func _tete(_dt: float) -> void: # le gros chat de pierre remue une oreille a chaque Patte reveillee
	var n := eveillees(); var soigne: bool = Etat.fait("ronron")
	if n != joints: joints = n; Modele.param(corps, "pale", [0.75, 0.5, 0.25, 0.0][n]); corps.get_node("dort").visible = n < 3; corps.get_node("eveil").visible = n >= 3; Modele.param(corps.get_node("rayures"), "allume", 0.25 * n)
	for x in ["oreilleG", "oreilleD"]: var o: Node3D = corps.get_node(x); o.rotation.z = sin(t * 1.1 + (0.0 if x == "oreilleG" else 2.0)) * 0.02 + (0.10 if x == "oreilleG" else -0.10) * maxf(0.0, sin(t * 9.0)) * clampf(sin(t * 0.7 + (1.0 if x == "oreilleG" else 4.0)) * 6.0 - 5.0, 0.0, 1.0) * mini(n, 2)
	corps.get_node("moustaches").position.y = corps.get_node("moustaches").get_meta("p").y + sin(t * 1.6) * 0.05
	if m.heros.global_position.distance_to(global_position) < 24.0 and reste <= 0.0: reste = 2.4; Sons.jouer("ronron", global_position + Vector3.UP * 3.0, [0.0, 0.25, 0.5, 0.8][n] if not soigne else 1.0, 0.7)
func _couler(dt: float) -> void: # une grosse bulle court dans la rigole, du bouchon jusqu'au couvercle
	if not actif:
		if m.etats.get(d.apres, false) and not fini: actif = true; fini = true; k = 0.0; corps.visible = true; Sons.jouer("bulles", m.heros.global_position)
		elif not m.etats.get(d.apres, false): fini = false
		return
	k += dt / float(d.duree); var pts: Array = d.pts; var q := minf(k, 0.9999) * (pts.size() - 1); var i := int(q); var p: Vector2 = pts[i].lerp(pts[i + 1], q - i); corps.global_position = Vector3(p.x, m.hauteur(p.x, p.y) + 0.35 + absf(sin(k * 30.0)) * 0.2, p.y); corps.scale = Vector3.ONE * (1.5 + 0.25 * sin(t * 25.0))
	if k >= 1.0: actif = false; corps.visible = false; m.etats[id] = true; m.plus_tard(0.3, func() -> void: m.etats[id] = false)
func _dans_vapeur(p: Vector3) -> bool: var q := (p - global_position).rotated(Vector3.UP, -rotation.y); return absf(q.z) < 0.4 and absf(q.x) < d.l / 2.0 + 0.3 and q.y > -1.0 and q.y < 8.0
