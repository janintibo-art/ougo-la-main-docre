class_name MecaDesert extends MecaVolcan
# Les choses du Desert : le sable qui danse, les echines qui conduisent le chant, les chanteurs du pays, les portes et barrieres de cotes, le sel, Tortillonne, le sablier, les Grandes Voix.
const SABLES := ["mare", "echine", "chanteur", "portecotes", "cotes", "sel", "danseur", "sablier", "voix", "jumeau", "petitscorpion", "nidscorpions", "tete", "grandescotes", "rosace", "vertebres"]
const LOURDS := ["bloc", "glacon", "tortue", "grenouille", "scarabee", "traineau"]
static var sable_m: ShaderMaterial; static var chute_m: ShaderMaterial
var danse := false; var chante := false; var liens := {}; var source := Vector3.ZERO; var entendu := 0.0; var muet := 0.0; var origine := Vector3.ZERO; var vue: Node3D; var bruit := 0.0; var ondule := 0.0
var bout := Vector2.ZERO; var ouvre := 0.0; var enterre: Node3D; var pris := {}; var seul := 0.0; var voix: Ronds; var crainte: Ronds; var gonfle := 0.0; var lueurs: Array = []; var poses: Array = []; var pose := 0; var fige := -1; var corps_b: StaticBody3D; var haut_a := 0.0; var haut_b := 0.0; var volet: StaticBody3D; var salut := 0.0

static func _sable(chute := false) -> ShaderMaterial:
	if sable_m == null:
		sable_m = ShaderMaterial.new(); chute_m = ShaderMaterial.new()
		for s: ShaderMaterial in [sable_m, chute_m]: s.shader = preload("res://shaders/sable.gdshader"); s.set_shader_parameter("traits", preload("res://images/traits.png")); s.set_shader_parameter("chute", float(s == chute_m))
	return chute_m if chute else sable_m
func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0); add_to_group("desert")
	match g:
		"mare": _mare()
		"echine": _echine()
		"chanteur": _chanteur()
		"portecotes":
			corps = Modele.creer("portecotes", 0.0, 0.025); add_child(corps); _solide(boite(Vector3(4.2, 16, 0.6)), 8.0, 1 | 16); vue = Modele.creer("boutos", 0.0, 0.02); vue.position.z = 0.8; add_child(vue); vue.get_node("flammeb").visible = false; add_to_group("ecoutent"); fini = Etat.fait(id); var b := global_position + global_basis.z * 0.8; bout = Vector2(b.x, b.z); if fini: _ecarter(true); ouvre = 1.0
		"cotes": _cotes()
		"sel":
			var c := MeshInstance3D.new()
			if d.has("r"): var y := CylinderMesh.new(); y.top_radius = d.r; y.bottom_radius = d.r; y.height = 0.05; y.radial_segments = 40; c.mesh = y
			else: var y := PlaneMesh.new(); y.size = d.t; c.mesh = y
			c.material_override = _sable(); c.set_instance_shader_parameter("couleur", Color("#ffe6ee") if d.get("duvet", false) else Color("#fff6ee")); c.set_instance_shader_parameter("creux", Color("#f0c4d6") if d.get("duvet", false) else Color("#dcd2ea")); c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.position.y = 0.05; add_child(c)
		"danseur": _serpent()
		"sablier": _sablier()
		"voix":
			corps = Modele.creer("grandevoix", 0.0, 0.03); add_child(corps); _solide(cylindre(1.15, 3.4), 1.7); add_to_group("interactif"); portee = 3.3; actif = Etat.fait(id); _lum(Color(d.c).lerp(Color.WHITE, 0.25), 2.6, 16.0); k = 1.0 if actif else 0.0; _colore()
		"jumeau": corps = Modele.creer("jumeau"); add_child(corps); _solide(cylindre(0.45, 1.3), 0.65); add_to_group("ecoutent"); var b := global_position + global_basis.z * float(d.get("loin", 1.2)); bout = Vector2(b.x, b.z); vue = Modele.creer("boutos", 0.0, 0.02); vue.position.z = float(d.get("loin", 1.2)); add_child(vue); _allumer(false)
		"petitscorpion": corps = Modele.creer("scorpion"); add_child(corps); if Etat.fait(id): queue_free()
		"nidscorpions": corps = Modele.creer("nidpaille"); corps.scale = Vector3(2.4, 2.0, 2.4); add_child(corps)
		"tete": corps = Modele.creer("tetelongcou", 0.0, 0.06); add_child(corps); for n in corps.get_children(): n.set_meta("p", n.position)
		"grandescotes": _village()
		"rosace": _rosace()
		"vertebres": _chemin()

static func dos_ane(l: float, y: float) -> ConvexPolygonShape3D: # un os couche : ses bords sont en pente, Ougo l'enjambe en marchant
	var c := ConvexPolygonShape3D.new(); var p := PackedVector3Array(); for s: float in [-1.0, 1.0]: for u: float in [-1.0, 1.0]: p.append(Vector3(s * 0.60, 0.0, u * l / 2.0)); p.append(Vector3(s * 0.12, y, u * maxf(0.05, l / 2.0 - 0.48)))
	c.points = p; return c

# ------------------------------------------------------------ formes a plat
func loin_de(p: Vector2) -> float: # du point au bord de la chose
	match g:
		"mare": var v := p - Chant.plat(global_position); return maxf(0.0, v.length() - d.r) if d.has("r") else Vector2(maxf(absf(v.x) - d.t.x / 2.0, 0.0), maxf(absf(v.y) - d.t.y / 2.0, 0.0)).length()
		"sablier": return maxf(0.0, p.distance_to(Chant.plat(global_position)) - 1.6)
	return p.distance_to(bout)
func _ramene(p: Vector2) -> Vector2: # le point de la mare le plus proche
	var c := Chant.plat(global_position); var v := p - c
	if d.has("r"): return c + v.limit_length(d.r)
	return c + v.clamp(-d.t / 2.0, d.t / 2.0)
func pres_de(l: Array) -> Vector2: # le point d'une ligne d'os le plus proche de la chose
	if g != "mare": return Chant.sur_ligne(Chant.plat(global_position) if g == "sablier" else bout, l)
	var mieux := Vector2.ZERO; var r := 1e9
	for i in l.size() - 1:
		var a := Chant.plat(l[i]); var b := Chant.plat(l[i + 1]); var q := Geometry2D.get_closest_point_to_segment(Chant.plat(global_position), a, b)
		for n in 8: q = Geometry2D.get_closest_point_to_segment(_ramene(q), a, b)
		var e := loin_de(q); if e < r: r = e; mieux = q
	return mieux
func dans(p: Vector3, marge := 0.0) -> bool:
	var v := Chant.plat(p) - Chant.plat(global_position); return v.length() < d.r - marge if d.has("r") else absf(v.x) < d.t.x / 2.0 - marge and absf(v.y) < d.t.y / 2.0 - marge

# ------------------------------------------------------------ ce qui ecoute
func entendre(ok: bool, de: Vector3, dt: float) -> void: # appele par la passe du chant, une fois par pas
	match g:
		"mare":
			if enterre and trajet >= 1.0: ok = false   # elle a rendu son tresor, elle se repose
			if d.get("toujours", false): ok = true; de = global_position
			if d.has("dure") and Etat.fait(d.dure): ok = false
			if ok: entendu += dt; muet = 0.0; origine = de
			else: muet += dt; entendu = 0.0
			if not danse and entendu > 0.3: danse = true; bruit = 0.0
			elif danse and muet > 0.15: danse = false; Sons.jouer("durcit", _pres_ougo(), 0.7)
		"portecotes":
			actif = ok; var r := _local(m.heros.global_position); var tout_pres := absf(r.x) < 2.6 and absf(r.y) < 5.0
			if not fini and tout_pres and r.z < -0.2 and r.z > -3.0: fini = true; Etat.faire(id); Sons.jouer("resolu", global_position); m.jeu.garder()
			var dedans := tout_pres and absf(r.z) < 0.72 and coll.collision_layer == 0; _ecarter(ok or fini or dedans)
		"sablier": actif = ok
		"jumeau": if ok != actif: _allumer(ok); if ok: Sons.jouer("os_chante", global_position, 0.8, 1.4)
func _local(p: Vector3) -> Vector3: return (p - global_position).rotated(Vector3.UP, -rotation.y)
func _pres_ougo() -> Vector3: var q := _ramene(Chant.plat(m.heros.global_position)); return Vector3(q.x, global_position.y, q.y)
func _ecarter(oui: bool) -> void: # ouverte tout de suite pour le corps ; le dessin suit
	if oui == (coll.collision_layer == 0): return
	coll.collision_layer = 0 if oui else 1 | 16; if t > 0.3: Sons.jouer("porte_cotes", global_position, 1.0, 1.0 if oui else 0.8)
func _allumer(oui: bool) -> void: actif = oui; m.etats[id] = oui; corps.get_node("flammec").visible = oui; vue.get_node("flammeb").visible = oui

# ------------------------------------------------------------ la mare de sable chanteur
func _mare() -> void:
	add_to_group("mares"); add_to_group("ecoutent"); var c := MeshInstance3D.new(); vue = c; fini = id != "" and Etat.fait(id)
	if d.has("r"): var y := CylinderMesh.new(); y.top_radius = d.r + 0.1; y.bottom_radius = d.r + 0.1; y.height = 0.06; y.radial_segments = 40; y.rings = 1; c.mesh = y
	else: var y := BoxMesh.new(); y.size = Vector3(d.t.x + 0.2, 0.06, d.t.y + 0.2); c.mesh = y
	c.material_override = _sable(); c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.position.y = 0.0; add_child(c)
	if not d.get("nue", false): # le bord de galets, et quelques coquillages
		var l: Array[Transform3D] = []; var bords: Array = []
		if d.has("r"):
			for i in roundi(TAU * d.r / 0.85): var a := i * TAU / roundi(TAU * d.r / 0.85); bords.append([Vector2(sin(a), cos(a)) * (d.r + 0.12), a])
		else:
			for s: float in [-1.0, 1.0]:
				for i in roundi(d.t.x / 0.85): bords.append([Vector2(-d.t.x / 2.0 + (i + 0.5) * 0.85, s * (d.t.y / 2.0 + 0.12)), 0.0 if s > 0 else PI])
				for i in roundi(d.t.y / 0.85): bords.append([Vector2(s * (d.t.x / 2.0 + 0.12), -d.t.y / 2.0 + (i + 0.5) * 0.85), PI / 2.0 * s])
		for b in bords: var y: float = m.hauteur(global_position.x + b[0].x, global_position.z + b[0].y) - global_position.y; if absf(y) < 0.4: l.append(Transform3D(Basis(Vector3.UP, b[1]), Vector3(b[0].x, y, b[0].y)))
		_semer("galetbord", l)
	if d.has("drapeau"): corps = Modele.creer("drapeau"); add_child(corps); corps.position.y = -0.9 if fini else 0.0
	if d.has("remonte"):
		var o: Dictionary = d.remonte; enterre = Modele.creer(o.m, 0.0, 0.025); add_child(enterre); enterre.rotation.y = o.get("a", 0.0); trajet = 1.0 if Etat.fait(o.id) else 0.0; if o.get("miroir", false): enterre.scale.x = -1.0
		if trajet >= 1.0: _remonte_fini(false)
		else: enterre.position.y = -float(o.haut)
	if d.has("flottent"): for f in d.flottent: var o := Modele.creer(f[0]); add_child(o); o.position = Vector3(f[1].x, 0.0, f[1].y); lueurs.append(o)
func _semer(nom: String, l: Array[Transform3D], lueur := 0.0, contour := 0.016) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Modele.maillage(nom); mm.instance_count = l.size(); for i in l.size(): mm.set_instance_transform(i, l[i])
	var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.material_override = Modele.mat(0.0, lueur, contour); add_child(x); if Etat.finesse < 2: x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return x
func _remonte_fini(neuf: bool) -> void:
	var o: Dictionary = d.remonte; enterre.position.y = 0.0; enterre.rotation.z = 0.0; if o.rayon > 0.0: _solide(cylindre(o.rayon, 2.0), 1.0)
	if not neuf: return
	Etat.faire(o.id); Sons.jouer("resolu", global_position); m.eclaboussure(global_position + Vector3.UP, Color("#ffe27a"), 20)
	if o.get("ambres", 0) > 0: Etat.ambres += int(o.ambres); Etat.change.emit(); Sons.jouer("ambre", global_position)
	m.hud.toast(o.dit); m.jeu.garder()
func _danser(dt: float) -> void:
	ondule = move_toward(ondule, float(danse), dt * (4.0 if danse else 7.0)); vue.set_instance_shader_parameter("danse", ondule); vue.set_instance_shader_parameter("origine", Vector4(origine.x, 0, origine.z, 0))
	if danse: bruit -= dt; if bruit <= 0.0: bruit = 1.9; var p := _pres_ougo(); if p.distance_to(m.heros.global_position) < 25.0: Sons.jouer("sable", p, 0.55, 1.0)
	for i in lueurs.size(): var o: Node3D = lueurs[i]; o.position.y = (0.10 + absf(sin(t * 7.0 + i)) * 0.14) * ondule if o.name.begins_with("calebasse") or i == 0 else lerpf(o.position.y, -0.35 * ondule, dt * 3.0); o.rotation.z = sin(t * 5.0 + i) * 0.2 * ondule
	for o in m.heros.copies: if is_instance_valid(o) and o is Objet and not o.mort: _porter_ou_noyer(o, dt)
	if corps and d.has("drapeau"): corps.position.y = lerpf(corps.position.y, -0.75 if fini else 0.0, dt * 3.0); corps.rotation.z = sin(t * 8.0) * 0.08 * ondule
	if enterre and trajet < 1.0:
		if danse: trajet = minf(1.0, trajet + dt / 2.5); if fmod(trajet, 0.4) < dt / 2.5: Sons.jouer("remonte", global_position, 0.8)
		enterre.position.y = -float(d.remonte.haut) * (1.0 - smoothstep(0.0, 1.0, trajet)); enterre.rotation.z = sin(t * 11.0) * 0.05 * ondule; if trajet >= 1.0: _remonte_fini(true)
func _porter_ou_noyer(o: Objet, dt: float) -> void:
	if o.enfoui > 0.0:
		if o.sable != self: return
		var dehors := not dans(o.global_position)
		if dehors:
			if o.enfoui < Objet.PROF or o.place_libre(): o.enfouir(o.enfoui - dt * 2.4, self)
			else: var v := Chant.plat(o.global_position) - _ramene(Chant.plat(o.global_position)); v = v.normalized() if v.length() > 0.01 else Vector2(0, 1); o.global_position += Vector3(v.x, 0, v.y) * dt * 2.0
		elif danse: o.enfouir(o.enfoui + dt * Objet.PROF, self)
		if o.enfoui >= Objet.PROF * 0.9 and id != "" and not fini and not dehors: fini = true; Etat.faire(id); m.etats[id] = true; Sons.jouer("resolu", global_position); m.jeu.garder()
		return
	if not danse or not dans(o.global_position) or absf(o.global_position.y - global_position.y) > 0.35 or o.lance != Vector3.ZERO or (is_instance_valid(o.porteur) and o.porteur): return
	if o is ObjetToundra and o.pilote: o._descendre_ici()   # le traineau cale : il ne garde pas Ougo assis sur du sable
	if o.leger(): return
	if o.id in LOURDS: o.enfouir(dt * Objet.PROF, self); return
	if o.id in ["ptero", "luciole", "chouette", "geyser", "grillon", "nuagedodu", "oeufballon"] or (is_instance_valid(o.lie) and o.lie) or o.pousse > 0.0 or (o is ObjetDesert and o.hote != null): return
	_pousser_loin(o, dt)
func _pousser_loin(o: Objet, dt: float) -> void: # ce qui est creux s'eloigne du chanteur
	var c := Chant.plat(global_position); var p := Chant.plat(o.global_position); var v := p - Chant.plat(origine); var dep := Vector2.ZERO
	if o is ObjetDesert and o.habitee and v.length() < 0.6: m.astuce("dessus", "Le chant vient de juste au-dessus : il ne pousse nulle part. Pose le grillon derrière la coquille !"); return
	if d.get("axe", "") == "x": dep = Vector2(signf(v.x) * 2.0, clampf((c.y - p.y) * 2.0, -0.5, 0.5))
	elif d.get("axe", "") == "z": dep = Vector2(clampf((c.x - p.x) * 2.0, -0.5, 0.5), signf(v.y) * 2.0)
	else: dep = v.normalized() * 2.0 if v.length() > 0.05 else Vector2.ZERO
	var q := p + dep * dt; var marge := 0.6
	if d.has("r"): q = c + (q - c).limit_length(maxf(d.r - marge, (p - c).length()))
	else: var l := Vector2(maxf(d.t.x / 2.0 - marge, absf(p.x - c.x)), maxf(d.t.y / 2.0 - marge, absf(p.y - c.y))); q = c + (q - c).clamp(-l, l)
	var pas := Vector3(q.x - p.x, 0, q.y - p.y); if pas.length() < 0.0002 or o._bute(pas, [o]) or not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o.global_position + Vector3.UP * 0.5, o.global_position + Vector3.UP * 0.5 + pas.normalized() * 0.6, 1)).is_empty(): return
	o.global_position += pas; if o is ObjetDesert and o.habitee: m.heros.porte = 0.2; if fmod(t, 1.0) < dt: Sons.jouer("barque", o.global_position, 0.7)

# ------------------------------------------------------------ l'echine : une ligne d'os a demi enfouis
func ligne() -> Array: return poses
func _echine() -> void:
	add_to_group("conducteurs"); rotation = Vector3.ZERO; poses = []; for p in d.pts: poses.append(Vector3(p.x, m.hauteur(p.x, p.y), p.y))
	global_position = poses[0]; var l: Array[Transform3D] = []; coll = StaticBody3D.new(); coll.collision_layer = 1; coll.collision_mask = 0; add_child(coll)
	for i in poses.size() - 1:
		var a: Vector3 = poses[i]; var b: Vector3 = poses[i + 1]; var n := maxi(1, roundi(a.distance_to(b) / 0.8)); var cap := atan2(b.x - a.x, b.z - a.z)
		var c0 := CollisionShape3D.new(); c0.shape = dos_ane(a.distance_to(b) + 0.4, 0.36); c0.transform = Transform3D(Basis(Vector3.UP, cap), (a + b) / 2.0 - global_position); coll.add_child(c0)
		for j in n: var p := a.lerp(b, (j + 0.5) / n); p.y = m.hauteur(p.x, p.z) - 0.02; var tr := Transform3D(Basis(Vector3.UP, cap), p - global_position); l.append(tr.scaled_local(Vector3(1, 1, a.distance_to(b) / n / 0.8)))
	_semer("vertebre", l).multimesh.mesh = _piece("vertebre", "vertebre"); vue = _semer_piece("vertebre", "flammev", l); vue.visible = false
	for q: Vector3 in [poses[0], poses[-1]]: if d.get("bouts", true): var o := Modele.creer("boutos", 0.0, 0.02); add_child(o); o.global_position = q; o.get_node("flammeb").visible = false; lueurs.append(o)
func _semer_piece(nom: String, piece: String, l: Array[Transform3D]) -> MultiMeshInstance3D:
	var x := _semer(nom, l, 0.9, 0.0); x.multimesh.mesh = _piece(nom, piece); x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return x
static func _piece(nom: String, piece: String) -> Mesh: var n: Node = (load("res://modeles/%s.glb" % nom) as PackedScene).instantiate(); var a: Mesh = (n.get_node(piece) as MeshInstance3D).mesh; n.free(); return a
func sonner() -> void:
	vue.visible = chante; for o in lueurs: o.get_node("flammeb").visible = chante
	if chante and t > 0.3: Sons.jouer("os_chante", source, 0.8); vue.multimesh.visible_instance_count = 1; k = 0.0

# ------------------------------------------------------------ les chanteurs du pays : grillons sauvages, cigales myopes
func _chanteur() -> void:
	add_to_group("chanteurs"); var cigale: bool = d.get("m", "grillon") == "cigale"; corps = Modele.creer(d.get("m", "grillon")); add_child(corps); voix = Ronds.creer(m, Chant.VOIX, Color("#3fe0d0")); add_child(voix)
	if cigale: _solide(cylindre(0.55, 1.2), 0.6); seul = 9.0
	else: crainte = Ronds.creer(m, d.get("peur", ObjetDesert.PEUR), Color("#ff9a3a"), false); add_child(crainte)
	if d.get("couvert", false): vue = Modele.creer("coquille"); add_child(vue); vue.get_node("nez").visible = false; corps.visible = false; _solide(cylindre(0.65, 1.0), 0.5, 4)
	if d.has("apprend"): add_to_group("interactif"); portee = 2.3; _marque(1.5)
func sentir(dt: float) -> void:
	var etait := chante; var peur: float = d.get("peur", ObjetDesert.PEUR)
	if d.get("m", "") == "cigale" or d.get("couvert", false) or m.heros.monture is ObjetDesert: seul += dt; chante = chante or seul > ObjetDesert.ATTEND
	else:
		var e := Chant.plat(m.heros.global_position - global_position).length()
		if e < peur: seul = 0.0; chante = false
		elif e > peur + 0.3: seul += dt; chante = chante or seul > ObjetDesert.ATTEND
		elif not chante: seul = 0.0
	if etait and not chante: Sons.jouer("grillon_peur", global_position, 0.8)
func _chantonner(dt: float) -> void:
	var e := m.heros.global_position.distance_to(global_position) as float; if e > 60.0: return
	gonfle = lerpf(gonfle, float(chante), minf(1.0, dt * 8.0)); var c := absf(sin(t * 9.0)) * gonfle; voix.montrer(global_position, chante and e < 45.0, dt)
	if d.get("m", "") == "cigale": corps.get_node("ailes").rotation.x = sin(t * 40.0) * 0.12; corps.get_node("corps").scale = Vector3(1.0 + 0.05 * c, 1.0 + 0.08 * c, 1.0 + 0.05 * c)
	else:
		corps.scale = Vector3(1.0 + 0.10 * c, 1.0 + 0.16 * c - 0.22 * (1.0 - gonfle), 1.0 + 0.10 * c); corps.get_node("tete").visible = chante; corps.get_node("cache").visible = not chante; corps.get_node("flammev").visible = chante; corps.get_node("antennes").rotation.z = sin(t * 18.0) * 0.15 * gonfle
		crainte.montrer(global_position, vue == null and e > 3.0 and e < float(d.get("peur", ObjetDesert.PEUR)) + 2.0 and not m.heros.monture is ObjetDesert, dt); if vue: vue.rotation.z = sin(t * 9.0) * 0.06 * gonfle; vue.position.y = c * 0.06
	bruit -= dt; if chante and bruit <= 0.0: bruit = 1.0; if e < 32.0: var air_ := "cigale" if d.get("m", "") == "cigale" else "grillon"; Sons.jouer(air_, global_position, 0.5, 1.0)
	if marque: marque.visible = not Etat.connus.has(d.apprend); marque.rotation.y = -rotation.y + sin(t * 1.5) * 0.4; marque.position.y = 1.5 + sin(t * 2.5) * 0.08

# ------------------------------------------------------------ barrieres de cotes : basse, grille, cascade, toit
func _cotes() -> void:
	fini = d.has("cond") and _conditions() or (id != "" and Etat.fait(id)) or Etat.fait(d.get("fini", ""))
	match d.sorte:
		"basse": corps = Modele.creer("cotebasse", 0.0, 0.025); add_child(corps); _solide(boite(Vector3(d.get("l", 5.8), 14.8, 0.6)), 8.6, 16)
		"grille":
			corps = Node3D.new(); add_child(corps); var n := ceili(d.l / 2.0); for i in n: var o := Modele.creer("grilleos"); corps.add_child(o); o.position.x = (i - (n - 1) / 2.0) * d.l / n; o.scale.x = d.l / n / 2.0
			_solide(boite(Vector3(d.l + 1.6, 16, 1.0)), 8.0, 1 | 16)
		"cascade":
			corps = Modele.creer("cascadesable", 0.0, 0.03); add_child(corps); vue = MeshInstance3D.new(); var y := BoxMesh.new(); y.size = Vector3(6.4, 7.6, 0.35); vue.mesh = y; vue.material_override = _sable(true); vue.position.y = 3.8; vue.set_instance_shader_parameter("couleur", Color("#ffd98a")); add_child(vue); _solide(boite(Vector3(9.4, 16, 0.6)), 8.0, 16)
		"toit":
			_solide(boite(Vector3(d.t.x, 4.9, d.t.y)), 11.45, 16); var en_x: bool = d.t.x > d.t.y; var l: Array[Transform3D] = []; var long: float = maxf(d.t.x, d.t.y); var large: float = minf(d.t.x, d.t.y); var n := int(long / 3.2)
			for i in (0 if d.get("nu", false) else n):
				for s: float in [-1.0, 1.0]:
					var p := Vector3((i + 0.5) / n * long - long / 2.0, 9.6, 0.0); var b := Basis(Vector3.RIGHT, s * PI / 2.0).scaled(Vector3.ONE * minf(1.0, large / 14.0)); if not en_x: p = Vector3(0.0, 9.6, p.x); b = Basis(Vector3.UP, PI / 2.0) * b
					l.append(Transform3D(b, p))
			var x := _semer("cotegeante", l); x.material_override = Modele.mat(0.0, 0.0, 0.03, 0.0, true)
	if fini and coll and d.sorte != "toit": coll.collision_layer = 0; ouvre = 1.0
func _barrer(dt: float) -> void:
	if d.sorte == "toit": return
	var h: Heros = m.heros; var r := _local(h.global_position); var oui := fini
	if not fini and ((d.has("cond") and _conditions()) or Etat.fait(d.get("fini", ""))): fini = true; oui = true; Etat.faire(id); Sons.jouer("porte_cotes", global_position)
	if d.sorte == "basse" and not oui: # elle ne se leve que pour revenir
		oui = h.monture == null and absf(r.x) < 3.0 and r.y < 4.0 and r.z < (1.0 if actif else -0.05) and r.z > -1.5; if oui != actif: actif = oui; Sons.jouer("porte_cotes", global_position, 0.7)
	coll.collision_layer = 0 if oui else ({"grille": 17}.get(d.sorte, 16)); ouvre = move_toward(ouvre, float(oui), dt * (3.0 if d.sorte == "basse" else 0.8))
	match d.sorte:
		"basse": corps.position.y = ouvre * 2.6
		"grille": corps.position.y = -5.2 * ouvre; corps.visible = ouvre < 1.0
		"cascade": vue.visible = ouvre < 1.0; vue.scale.y = maxf(0.02, 1.0 - ouvre); vue.position.y = 7.6 - 3.8 * vue.scale.y
	if not fini and d.has("dit") and reste <= 0.0 and absf(r.z) < 1.1 and absf(r.x) < 3.0 and absf(r.y) < 3.0 and h.monture == null: reste = 9.0; m.hud.toast(d.dit)

# ------------------------------------------------------------ Tortillonne : trois poses echangees dans un nuage de sable
const TEMPS := [3.0, 1.0, 3.0, 1.0, 5.0, 1.0]   # couchee, nuage, bosses, nuage, grand dos, nuage
func _serpent() -> void:
	for n in ["serpent_couche", "serpent_bosses", "serpent_dos"]: var o := Modele.creer(n, 0.0, 0.03); add_child(o); poses.append(o); o.visible = false
	jet = Vapeur.creer(34, 2.2); jet.gros = 3.0; jet.scale = Vector3(1, 1, 1); jet.custom_aabb = AABB(Vector3(-16, -1, -5), Vector3(34, 9, 10)); add_child(jet); jet.set_process(false); jet.set_instance_shader_parameter("couleur", Color("#ffd98a"))
	# le grand dos : une rampe, un palier, une rampe, et ses rambardes
	corps_b = StaticBody3D.new(); corps_b.collision_mask = 0; corps_b.collision_layer = 0; add_child(corps_b); volet = StaticBody3D.new(); volet.collision_mask = 0; volet.collision_layer = 0; add_child(volet)
	for s: Array in [[Vector2(-13.0, 0.0), Vector2(0.5, 6.75)], [Vector2(0.5, 6.75), Vector2(2.5, 6.75)], [Vector2(2.5, 6.75), Vector2(16.0, 13.5)]]:
		var a: Vector2 = s[0]; var b: Vector2 = s[1]; var l := a.distance_to(b); var ang := (b - a).angle(); var tr := Transform3D(Basis(Vector3.BACK, ang), Vector3((a.x + b.x) / 2.0, (a.y + b.y) / 2.0, 0.0)); var c := CollisionShape3D.new(); c.shape = boite(Vector3(l, 0.5, 3.2)); c.transform = tr.translated_local(Vector3.DOWN * 0.25); corps_b.add_child(c)
		for z: float in [-1.7, 1.7]: var q := CollisionShape3D.new(); q.shape = boite(Vector3(l, 1.4, 0.3)); q.transform = tr.translated_local(Vector3(0, 0.5, z)); volet.add_child(q)
	_maille("serpent_bosses", poses[1].get_node("serpent"), 1); coll.collision_layer = 0; pose = 0; fini = Etat.fait(d.fini); if fini: _figer(2)
func dessus_en(x: float) -> float: return clampf((x + 13.0) * 0.5, 0.0, 6.75) if x < 2.5 else 6.75 + (x - 2.5) * 0.5   # hauteur du grand dos
func _figer(p: int) -> void: # -1 : il danse, sans corps ; sinon la pose devient dure
	fige = p; corps_b.collision_layer = 1 if p == 2 else 0; volet.collision_layer = 16 if p == 2 else 0; coll.collision_layer = 1 if p == 1 else 0; if p < 0: return
	pose = p; for i in 3: poses[i].visible = i == p
	jet.visible = false; poses[2].get_node("flammed").visible = true; var h: Heros = m.heros; if h == null or not h.is_inside_tree(): return
	var r := _local(h.global_position) # Ougo est dans la forme : on le pose au bord
	if absf(r.z) < 1.95 and ((p == 2 and r.x > -13.4 and r.x < 16.4 and r.y < dessus_en(r.x) - 0.12) or (p == 1 and r.x > -13.0 and r.x < 15.0 and r.y < 2.0)): h.global_position = global_position + global_basis * Vector3(r.x, 0.06, 2.7 * (1.0 if r.z >= 0.0 else -1.0)); h.velocity = Vector3.ZERO; m.eclaboussure(h.global_position, Color("#ffcf73"), 10)
func _onduler(dt: float) -> void:
	var mer: MecaDesert = null; for x in get_tree().get_nodes_in_group("mares"): if x.id == d.mare: mer = x
	if not fini and Etat.fait(d.fini): fini = true; _figer(2); Sons.jouer("serpent_dore", global_position)
	if fini or mer == null: return
	if not mer.danse:
		if fige < 0:
			_figer(pose)
			if trajet > 0.0:
				Sons.jouer("serpent", _pres(m.heros.global_position), 1.0)
				if pose == 2: m.hud.toast("Tortillonne s'est figée en grand dos : on dirait un escalier !")
				else: m.astuce("pose", "Le sable garde la pose. Quand ça rechante, elle change.")
		return
	if fige >= 0: _figer(-1); trajet = 1.0; phase = [0, 2, 4][pose]; temps = 0.0
	temps += dt
	if temps > TEMPS[phase]: temps = 0.0; phase = (phase + 1) % 6; Sons.jouer("serpent_dore" if phase == 4 else "serpent", _pres(m.heros.global_position), 0.8)
	var nuage := phase % 2 == 1; pose = int(phase / 2.0); jet.visible = nuage
	for i in 3: poses[i].visible = i == (pose if not nuage or temps < 0.5 else (pose + 1) % 3)
	poses[2].get_node("flammed").visible = phase >= 4; poses[pose].position.y = sin(t * 9.0) * 0.06
	if nuage: for i in 34: var s := sin(minf(1.0, temps) * PI) * (2.6 + sin(i * 2.4)); jet.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i * 1.3).scaled(Vector3.ONE * maxf(0.02, s)), Vector3(-13.0 + 29.0 * (i / 33.0), 0.6 + (i * 7 % 5) * 0.9 * minf(1.0, temps * 2.0), sin(i * 2.4) * 1.6)))
func _pres(p: Vector3) -> Vector3: return global_position + (p - global_position).limit_length(12.0)

# ------------------------------------------------------------ le sablier : deux colonnes qui se vident l'une dans l'autre
func _sablier() -> void: # la chose est en A ; b : la place de B
	add_to_group("ecoutent"); corps = Modele.creer("colonnesable", 0.0, 0.025); add_child(corps); vue = Modele.creer("colonnesable", 0.0, 0.025); add_child(vue); haut_a = d.haut; haut_b = 0.1; if Etat.fait(d.volet): haut_a = 0.1; haut_b = d.haut
	_solide(cylindre(1.6, 9.0), -4.5); corps_b = StaticBody3D.new(); corps_b.collision_layer = 1; corps_b.collision_mask = 0; var c := CollisionShape3D.new(); c.shape = cylindre(1.6, 9.0); c.position.y = -4.5; corps_b.add_child(c); add_child(corps_b); corps_b.set_meta("berceau", true); corps_b.global_position = Vector3(d.b.x, global_position.y, d.b.y); vue.global_position = corps_b.global_position
	volet = StaticBody3D.new(); volet.collision_layer = 16; volet.collision_mask = 0; var v := CollisionShape3D.new(); v.shape = boite(Vector3(5.0, 7.0, 0.5)); v.position.y = 3.2; volet.add_child(v); add_child(volet); volet.global_position = d.barre; enterre = Modele.creer("portecotes", 0.0, 0.025); add_child(enterre); enterre.global_position = d.barre; _poser_colonnes()
func _poser_colonnes() -> void: coll.position.y = haut_a; corps.position.y = haut_a; corps_b.position.y = haut_b; vue.position.y = haut_b
func _sur_b(p: Vector3, marge := 0.0) -> bool: var v := p - corps_b.global_position; return absf(v.y) < 0.35 and Vector2(v.x, v.z).length() < 1.6 + marge
func _couler_sable(dt: float) -> void:
	var h: Heros = m.heros; var dessus := (h.au_sol or h.monture is ObjetDesert) and _sur_b(h.global_position); var avant_b := haut_b; muet = 0.0 if actif or dessus else muet + dt
	if actif or (dessus and Etat.fait(d.volet)): haut_b = minf(d.haut, haut_b + 1.2 * dt)
	elif muet > 4.0 and (not Etat.fait(d.volet) or h.global_position.y < 4.0):
		var q := h.global_position - corps_b.global_position; if not (q.y < 0.0 and q.y > -9.0 and Vector2(q.x, q.z).length() < 1.6): haut_b = maxf(0.1, haut_b - 2.4 * dt)
	var dep := haut_b - avant_b
	if dep != 0.0:
		var l: Array = [h] if dessus and h.monture == null else []; for o in h.copies: if is_instance_valid(o) and o is Node3D and not o is Pont and not o.mort and _sur_b(o.global_position): l.append(o)
		if dep > 0.0 and h in l and h.test_move(h.global_transform, Vector3.UP * (dep + 0.04)): haut_b = avant_b; dep = 0.0
		haut_a = float(d.haut) + 0.1 - haut_b; _poser_colonnes(); for x in l: x.global_position.y += dep; if x == h: x.velocity.y = 0.0
		if dessus: h.porte = 0.2
		bruit -= dt; if bruit <= 0.0: bruit = 1.9; Sons.jouer("colonne", corps_b.global_position, 0.7, 1.0)
	var r: Vector3 = h.global_position - volet.global_position; var passe: bool = Etat.fait(d.volet); var oui := passe or (dessus and haut_b >= float(d.haut) - 0.3) or (r.z < (1.2 if volet.collision_layer == 0 else -0.1) and r.z > -14.0 and absf(r.x) < 4.0 and r.y > -1.5)
	if not passe and r.z < -0.5 and r.z > -14.0 and absf(r.x) < 3.0 and r.y > -1.5: Etat.faire(d.volet); Sons.jouer("resolu", volet.global_position); m.jeu.garder()
	if oui != (volet.collision_layer == 0): volet.collision_layer = 0 if oui else 16; Sons.jouer("porte_cotes", volet.global_position)
	ouvre = move_toward(ouvre, float(oui), dt * 3.0); _tourner_cotes(enterre, ouvre)
func _tourner_cotes(x: Node3D, o: float) -> void: x.get_node("coteG").rotation.y = -1.45 * o; x.get_node("coteD").rotation.y = 1.45 * o; x.get_node("noeud").visible = o < 0.4

# ------------------------------------------------------------ les Grandes Voix, et le squelette qui se rallume
static func voix_eveillees() -> int: return int(Etat.fait("voix_o")) + int(Etat.fait("voix_n")) + int(Etat.fait("voix_s"))
static func scorpions() -> int:
	var n := 0; for i in 5: n += int(Etat.fait("scorpion_%d" % (i + 1)))
	return n
func _colore() -> void: # k = 0 : elle dort ; 1 : elle chante
	Modele.param(corps, "pale", 0.6 * (1.0 - k)); Modele.param(corps.get_node("pavillon"), "couleur", Color("#ddd6e8").lerp(Color(d.c), k)); Modele.param(corps.get_node("pavillon"), "allume", 0.35 * k); corps.get_node("dort").visible = k < 0.5; corps.get_node("eveil").visible = k >= 0.5; lumiere.visible = k > 0.02; lumiere.light_energy = 1.7 * k
const TIERS := [["voix_o", "#4aa8ff"], ["voix_n", "#ff7ab8"], ["voix_s", "#ffd166"]]
func _village() -> void: # les grandes cotes de Grand-Pere, au-dessus des huttes ; un tiers par Voix
	for i in 6:
		for s: float in [-1.0, 1.0]:
			var o := Modele.creer("cotegeante", 0.0, 0.03); Modele.effacable(o, 0.03); add_child(o); var x := s * 9.5; var z := -10.0 + i * 4.0; o.position = Vector3(x, 0, z); o.position.y = m.hauteur(global_position.x + x, global_position.z + z) - global_position.y; o.rotation.y = PI / 2.0 * -s; lueurs.append([o, int(i / 2.0)])
			_solide(cylindre(0.42, 3.0), 1.5); coll.position = o.position
	add_to_group("interactif"); portee = 11.6; joints = -1
func _rosace() -> void: # un dessin de sable, au milieu de la place : trois Voix, trois couleurs
	Ronds.creer(m, 1.0, Color.WHITE, false).free()
	for v in 3:
		var l: Array[Transform3D] = []
		match v:
			0: for r: float in [1.2, 2.9]: for i in int(r * 13.0): var a := i * TAU / int(r * 13.0); l.append(Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * r, 0.03, cos(a) * r)))
			1:
				for q in 6:
					for i in 14:
						var s := i / 13.0
						for c: float in [-1.0, 1.0]: var a := q * TAU / 6.0 + c * sin(s * PI) * 0.34; var r := 1.3 + s * 1.5; l.append(Transform3D(Basis(Vector3.UP, a + PI / 2.0 - c * cos(s * PI) * 0.7), Vector3(sin(a) * r, 0.03, cos(a) * r)))
			2:
				for q in 5:
					var p := Vector2.from_angle(q * TAU / 5.0) * 1.05; var b := Vector2.from_angle((q + 2) * TAU / 5.0) * 1.05
					for i in 7: var e := p.lerp(b, i / 6.0); l.append(Transform3D(Basis(Vector3.UP, -(b - p).angle()), Vector3(e.x, 0.035, e.y)))
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Ronds.trait_m; mm.instance_count = l.size(); for i in l.size(): mm.set_instance_transform(i, l[i].scaled_local(Vector3(0.62, 1.0, 0.8)))
		var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.material_override = Modele.mat(0.0, 0.15, 0.0); x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(x); lueurs.append(x); x.set_instance_shader_parameter("couleur", Color(TIERS[v][1])); x.visible = Etat.fait(TIERS[v][0])
func _chemin() -> void: # les vertebres du chemin, qui s'allument sous les pas
	rotation = Vector3.ZERO; global_position = Vector3.ZERO; var l: Array[Transform3D] = []
	for i in d.pts.size() - 1:
		var a: Vector2 = d.pts[i]; var b: Vector2 = d.pts[i + 1]; var n := int(a.distance_to(b) / 1.9)
		for j in n: var p := a.lerp(b, (j + 0.5) / n); l.append(Transform3D(Basis(Vector3.UP, atan2(b.x - a.x, b.y - a.y)), Vector3(p.x, m.hauteur(p.x, p.y) - 0.27, p.y)))
	_semer("vertebre", l).multimesh.mesh = _piece("vertebre", "vertebre"); var eteint: Array[Transform3D] = []; for x in l: eteint.append(x.scaled_local(Vector3.ONE * 0.001)); poses.append(x)
	vue = _semer_piece("vertebre", "flammev", eteint); vue.position.y = 0.012
func invite() -> String:
	match g:
		"chanteur": return "" if not d.has("apprend") or Etat.connus.has(d.apprend) else "Poser la main : " + Empreintes.TOUT[d.apprend].nom
		"voix": return "" if actif else "Poser la main sur la Grande Voix"
		"grandescotes": return "Taper sur la côte" if _cote_pres() >= 0 else ""
	return ""
func _cote_pres() -> int:
	for i in lueurs.size(): if lueurs[i][0].global_position.distance_to(m.heros.global_position) < 1.5: return i
	return -1
func agir(h: Heros) -> void:
	match g:
		"chanteur": if Etat.apprendre(d.apprend): h.geste = 0.8; Sons.jouer("memoriser", global_position); m.eclaboussure(global_position + Vector3.UP); m.hud.carte_empreinte(d.apprend)
		"voix":
			actif = true; Etat.faire(id); h.geste = 1.0; Sons.jouer("grandevoix", global_position); m.secousse(0.3)
			for i in 6: m.eclaboussure(global_position + Vector3(randf_range(-2, 2), randf_range(1, 4), randf_range(-2, 2)), Color(d.c))
			create_tween().tween_method(func(x: float) -> void: k = x; _colore(), 0.0, 1.0, 1.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			var n := 0; for b in m.d.buts: n += int(Etat.fait(b[0]))
			m.hud.gain("Une Grande Voix se réveille !", ("Un tiers de Grand-Père retrouve ses couleurs. Il en reste %d." % (m.d.buts.size() - n)) if n < m.d.buts.size() else m.d.buts_finis); m.jeu.garder()
		"grandescotes": h.geste = 0.5; pose = _cote_pres(); salut = 2.4; Sons.jouer("os_chante", h.global_position, 1.0, 0.7); Sons.jouer("porte_cotes", h.global_position, 0.6)

func _physics_process(dt: float) -> void:
	t += dt; reste = maxf(0.0, reste - dt); var h: Heros = m.heros; if h == null: return
	match g:
		"mare": _danser(dt)
		"echine": if chante and vue.multimesh.visible_instance_count >= 0: k += dt * 4.0; var n: int = vue.multimesh.instance_count; vue.multimesh.visible_instance_count = -1 if k >= 1.0 else maxi(1, int(n * k))
		"chanteur": _chantonner(dt)
		"portecotes": ouvre = move_toward(ouvre, float(coll.collision_layer == 0), dt / 0.35); _tourner_cotes(corps, ouvre); vue.get_node("flammeb").visible = actif
		"cotes": _barrer(dt)
		"danseur": _onduler(dt)
		"sablier": _couler_sable(dt)
		"voix": corps.scale = Vector3.ONE * (1.0 + 0.02 * k * sin(t * 5.0)); if not actif: corps.rotation.z = sin(t * 0.9) * 0.012
		"jumeau":
			corps.get_node("tete").rotation.z = sin(t * (8.0 if actif else 1.2)) * (0.2 if actif else 0.05)
			if d.has("avec") and not Etat.fait(d.fait): k = k + dt if actif and m.est_actif(d.avec) else 0.0; if k > 1.0: Etat.faire(d.fait); Sons.jouer("resolu", global_position)
		"petitscorpion": _petit(dt)
		"nidscorpions":
			var n := scorpions() if not Etat.fait("reine") else 0
			while tas.size() < n: var o := Modele.creer("scorpion"); add_child(o); var a := tas.size() * 1.257; o.position = Vector3(cos(a) * 0.7, 0.16, sin(a) * 0.7); o.rotation.y = -a; tas.append(o)
			for i in tas.size(): tas[i].visible = i < n; tas[i].position.y = 0.16 + absf(sin(t * 3.0 + i * 1.7)) * 0.12
		"tete": _baille(dt)
		"grandescotes":
			salut = maxf(0.0, salut - dt); var n := voix_eveillees(); if n != joints or salut > 0.0 or bruit > 0.0:
				joints = n; bruit = salut; for i in lueurs.size(): var x: Array = lueurs[i]; var eu: bool = Etat.fait(TIERS[x[1]][0]); var q := clampf(1.0 - absf((2.4 - salut) * 6.0 - absf(int(i / 2.0) - int(pose / 2.0))) * 0.6, 0.0, 1.0) if salut > 0.0 else 0.0; Modele.param(x[0], "couleur", Color.WHITE.lerp(Color(TIERS[x[1]][1]), 0.45 if eu else 0.0).lerp(Color("#3fe0d0"), q)); Modele.param(x[0], "allume", (0.12 if eu else 0.0) + 0.5 * q)
		"rosace": for v in 3: if Etat.fait(TIERS[v][0]) and not lueurs[v].visible: lueurs[v].visible = true; lueurs[v].scale = Vector3.ONE * 0.05; create_tween().tween_property(lueurs[v], "scale", Vector3.ONE, 2.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"vertebres":
			if fmod(t, 0.1) < dt: for i in poses.size(): if not pris.has(i) and Vector2(poses[i].origin.x - h.global_position.x, poses[i].origin.z - h.global_position.z).length() < 0.8 and h.au_sol: pris[i] = true; vue.multimesh.set_instance_transform(i, poses[i]); Sons.jouer("os_chante", h.global_position, 0.25, 1.0 + 0.08 * (pris.size() % 8)); break
func _petit(dt: float) -> void: # il plonge des qu'il voit Ougo debout ; il ne grimpe que sur une coquille
	if fini: return
	var h: Heros = m.heros; var e := Chant.plat(h.global_position - global_position).length(); var cachee: bool = h.monture is ObjetDesert; var peur := not cachee and e < 5.0; if peur: reste = 3.0
	var dehors := cachee or reste <= 0.0; if dehors != actif: actif = dehors; if not dehors: Sons.jouer("petit_scorpion", global_position, 0.8); m.poussiere(global_position)
	k = move_toward(k, float(dehors), dt * 4.0); corps.position.y = -0.5 * (1.0 - k); corps.visible = k > 0.05; corps.get_node("queue").rotation.x = sin(t * 5.0) * 0.2; if e < 14.0 and not cachee: rotation.y = lerp_angle(rotation.y, atan2(h.global_position.x - global_position.x, h.global_position.z - global_position.z), dt * 4.0)
	temps = temps + dt if cachee and e < 6.0 else 0.0
	if temps > 1.5: fini = true; Etat.faire(id); Sons.jouer("petit_scorpion", global_position); var o := h.monture.global_position + Vector3.UP * 1.05; var de := global_position; m.hud.toast("Clic clic ! Un petit scorpion grimpe sur la coquille. (%d sur 5)" % scorpions()); m.jeu.garder(); var w := create_tween(); w.tween_method(func(x: float) -> void: global_position = de.lerp(o, x) + Vector3.UP * sin(x * PI) * 1.2, 0.0, 1.0, 0.7); w.tween_interval(1.2); w.tween_property(corps, "scale", Vector3.ONE * 0.02, 0.3); w.tween_callback(queue_free)
func _baille(dt: float) -> void: # la tete de Grand-Pere ouvre la bouche quand les trois Voix chantent
	var n := voix_eveillees(); k = move_toward(k, float(n >= 3), dt * 0.5); corps.get_node("dort").visible = n < 3; corps.get_node("eveil").visible = n >= 3; corps.get_node("machoire").position.y = corps.get_node("machoire").get_meta("p").y + 4.15 * k + sin(t * 1.1) * 0.04; if n != joints: joints = n; Modele.param(corps, "pale", [0.6, 0.4, 0.2, 0.0][n])
