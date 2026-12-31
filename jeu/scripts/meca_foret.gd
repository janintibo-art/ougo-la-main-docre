class_name MecaForet extends Mecanisme
# Les choses de la Foret des Arbres-Dragons : geants, terrasses, escaliers, ecorces, terre noire, Grandes Fleurs, totems, course, pierres de voyage.
const GENRES := ["geant", "mere", "terrasse", "escalier", "ecorce", "terreau", "fleur", "moussu", "totems", "totemt", "course", "voyage", "tronccouche", "nid"]
static var formes := {}   # maillages de collision, partages
var petales: Array = []; var veine: MultiMeshInstance3D; var tetes: Array = []; var tour := 0; var angle := 0.0; var rang := -1; var anneau: MeshInstance3D; var temps := 0.0; var rire := 0.0

func _maille(nom: String, noeud: Node3D, couche := 1) -> void: # collision exacte d'une partie du modele
	if not formes.has(nom): var m3: Mesh = noeud.get_meta("entier") if noeud.has_meta("entier") else (noeud as MeshInstance3D).mesh; var f: ConcavePolygonShape3D = m3.create_trimesh_shape(); f.backface_collision = true; formes[nom] = f
	_solide(formes[nom], 0.0, couche)
func _arbre(nom: String, contour: float) -> void: # tronc et feuillage qui s'effacent devant la camera
	corps = Modele.creer(nom); Modele.effacable(corps, contour)
	add_child(corps); if d.get("droit", false): _solide(cylindre(2.05, 18.0), 9.0, 1 | 64)   # un escalier passe sur ses racines
	else: _maille(nom, corps.get_node("tronc"), 1 | 64)
func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0)
	match g:
		"geant": _arbre("geant", 0.05)
		"mere":
			_arbre("arbremere", 0.09); actif = Etat.fait("cerf"); k = 0.0 if actif else 1.0; _teint()
		"terrasse": corps = Modele.creer("terrasse"); Modele.effacable(corps, 0.03); add_child(corps); _plancher()
		"tronccouche": corps = Modele.creer("tronccouche", 0.0, 0.03); add_child(corps); _maille("tronccouche", corps.get_node("sol"))
		"nid": corps = Modele.creer("nid", 0.0, 0.02); add_child(corps)
		"escalier": _escalier()
		"ecorce":
			add_to_group("ecorce"); var n := ceili(d.haut); for i in n: var o := Modele.creer("ecorce", 0.0, 0.02); o.position.y = i * d.haut / n; o.scale.y = d.haut / n; add_child(o)
			_solide(boite(Vector3(2.4, d.haut, 1.6)), d.haut / 2.0); coll.position.z = -0.6   # epaisse : pas de fente entre l'ecorce et la falaise
		"terreau": corps = Modele.creer("terreau"); add_child(corps); add_to_group("terreau")
		"fleur":
			corps = Modele.creer("grandefleur", 0.0, 0.03); add_child(corps); _solide(cylindre(0.7, 3.0), 1.5); add_to_group("interactif"); portee = 3.2; actif = Etat.fait(id); k = 1.0 if actif else 0.0
			for i in 7: var p: Node3D = corps.get_node("petale%d" % i); petales.append(p); Modele.param(p, "couleur", Color(d.c))
			_lum(Color(d.c).lerp(Color.WHITE, 0.35), 3.2, 20.0); _veine(); _ouvre()
		"moussu": corps = Modele.creer("moussu"); add_child(corps); add_to_group("interactif"); portee = 1.7; if Etat.fait(id): queue_free()
		"totems":
			fini = Etat.fait(id)
			for i in 4:
				var o := MecaForet.new(); o.m = m; o.d = {"g": "totemt", "n": i}; o.chef = self; var a := i * PI / 2.0; o.position = Vector3(sin(a), 0, cos(a)) * 3.4; o.position.y = m.hauteur(global_position.x + o.position.x, global_position.z + o.position.z) - global_position.y; tetes.append(o); add_child(o)
				o.tour = 2 if fini else DEPART[i]; o.angle = o._but(); o._tourne(1.0)
		"totemt": corps = Modele.creer("totemt"); add_child(corps); rotation.y = d.n * PI / 2.0; _solide(cylindre(0.72, 2.0), 1.0); add_to_group("interactif"); portee = 1.8; Modele.param(corps.get_node("tete"), "couleur", CHOEUR[d.n].lerp(Color.WHITE, 0.25))
		"course":
			corps = Modele.creer("fanion"); add_child(corps); add_to_group("interactif"); portee = 2.0; _solide(cylindre(0.2, 2.5), 1.25); d.pts = d.pts.map(func(p: Vector3) -> Vector3: return p - Vector3.UP * 0.9 if d.get("air", false) else Vector3(p.x, (maxf(m.hauteur(p.x, p.z), m.eau) if m.lave or m.lagon else m.hauteur(p.x, p.z)) + p.y, p.z))
			anneau = MeshInstance3D.new(); var to := TorusMesh.new(); to.inner_radius = 1.05; to.outer_radius = 1.4; anneau.mesh = to; anneau.material_override = BulleBlanche.uni(Color("#ffd23f")); anneau.top_level = true; anneau.visible = false; add_child(anneau)
		"voyage": corps = Modele.creer("pierrevoyage"); add_child(corps); _solide(boite(Vector3(1.3, 2.6, 0.7)), 1.3); add_to_group("interactif"); portee = 2.2; actif = Etat.fait("voyage_" + id); _lum(Color("#ff8a4a"), 1.4, 5.0); _main()

func _plancher() -> void: # demi-lune pleine, sans les fentes entre les planches
	if not formes.has("terrasse"):
		var f := PackedVector3Array(); var n := 24
		for i in n:
			var a0 := -1.8 + 3.6 * i / n; var a1 := -1.8 + 3.6 * (i + 1) / n; var s0 := Vector3(sin(a0), 0, cos(a0)); var s1 := Vector3(sin(a1), 0, cos(a1)); var b := Vector3.DOWN * 0.22
			for y: Vector3 in [Vector3.ZERO, b]: f.append_array([s0 * 1.7 + y, s0 * 5.6 + y, s1 * 5.6 + y, s0 * 1.7 + y, s1 * 5.6 + y, s1 * 1.7 + y])
			f.append_array([s0 * 5.6, s0 * 5.6 + b, s1 * 5.6 + b, s0 * 5.6, s1 * 5.6 + b, s1 * 5.6])
		var s := ConcavePolygonShape3D.new(); s.backface_collision = true; s.set_faces(f); formes["terrasse"] = s
	_solide(formes["terrasse"], 0.0)
# ------------------------------------------------------------ escalier de champignons autour d'un tronc
func _escalier() -> void: # de = angle du bas, tour = angle parcouru (signe), haut
	rotation = Vector3.ZERO; var n := roundi(d.haut / 0.42); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Modele.maillage("polypore"); mm.instance_count = n
	for i in n: var a: float = d.de + d.tour * (i + 0.5) / n; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 3.15, d.haut * minf(1.0, (i + 0.75) / n / 0.95) - 0.01, cos(a) * 3.15)))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = Modele.mat(0.0, 0.0, 0.02, 0.0, true); add_child(mi)
	var f := PackedVector3Array(); var q := n * 3   # pente lisse sous les marches, a plat juste avant la terrasse
	for i in q:
		var a0: float = d.de + d.tour * i / q; var a1: float = d.de + d.tour * (i + 1) / q; var y0: float = d.haut * minf(1.0, i / 0.95 / q); var y1: float = d.haut * minf(1.0, (i + 1) / 0.95 / q)
		var p := [Vector3(sin(a0) * 1.8, y0, cos(a0) * 1.8), Vector3(sin(a0) * 4.25, y0, cos(a0) * 4.25), Vector3(sin(a1) * 4.25, y1, cos(a1) * 4.25), Vector3(sin(a1) * 1.8, y1, cos(a1) * 1.8)]
		f.append_array([p[0], p[1], p[2], p[0], p[2], p[3]])
	var s := ConcavePolygonShape3D.new(); s.backface_collision = true; s.set_faces(f); _solide(s, 0.0)

# ------------------------------------------------------------ Grandes Fleurs et veines de seve
func _ouvre() -> void: # k = 0 fermee, 1 ouverte
	for i in 7: var a := i * TAU / 7.0; var s := Vector3(sin(a), 0, cos(a)); petales[i].transform.basis = Basis(Vector3.UP.cross(s).normalized(), k * (1.15 + 0.12 * (i % 2)))
	Modele.param(corps, "pale", 0.85 * (1.0 - k)); Modele.param(corps.get_node("coeur"), "allume", 0.6 * k); lumiere.visible = k > 0.02; lumiere.light_energy = 1.7 * k
func _veine() -> void: # perles de seve, de la fleur a l'Arbre-Mere
	var pts: Array[Vector3] = []; var v: Array = d.get("veine", [])
	for i in v.size() - 1:
		var l: float = v[i].distance_to(v[i + 1]); for j in int(l / 1.15): var p: Vector2 = v[i].lerp(v[i + 1], j * 1.15 / l); var y: float = m.hauteur(p.x, p.y); if y > -0.8: pts.append(Vector3(p.x + sin(j * 1.7) * 0.18, y + 0.02, p.y + cos(j * 2.3) * 0.18))
	if pts.is_empty(): return
	for z in 2: # eteintes, puis allumees
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Modele.maillage("perleseve"); mm.instance_count = pts.size(); for i in pts.size(): mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * ((0.75 + 0.25 * sin(i * 2.1)) * (0.8 + 0.25 * z))), pts[i]))
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.top_level = true; mi.material_override = Modele.mat(0.0, 0.0 if z == 0 else 0.7, 0.012 if z == 0 else 0.0); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi); mi.global_transform = Transform3D.IDENTITY; mi.set_instance_shader_parameter("couleur", Color("#b9a9c4") if z == 0 else Color(d.c))
		if z == 1: veine = mi; mm.visible_instance_count = -1 if actif else 0
func _teint() -> void: # l'Arbre-Mere retrouve ses couleurs
	Modele.param(corps, "pale", 0.72 * k); corps.get_node("dort").visible = k > 0.5; corps.get_node("eveil").visible = k <= 0.5

# ------------------------------------------------------------ totems qui tournent
const DEPART := [1, 3, 0, 2]   # quarts de tour au debut ; 2 = regarde le centre
func _but() -> float: return tour * PI / 2.0
func _tourne(v: float) -> void: angle = lerp_angle(angle, _but(), v); corps.get_node("tete").rotation.y = angle
func _pousse(i: int) -> void: # toucher un totem le tourne, lui et son voisin
	if fini: return
	for q in [i, (i + 1) % 4]: tetes[q].tour = (tetes[q].tour + 1) % 4; Sons.jouer("dalle", tetes[q].global_position, 0.8, 1.0 + 0.12 * q); m.eclaboussure(tetes[q].global_position + Vector3.UP * 0.7, Color("#ffd8a0"), 5)
	if tetes.all(func(x: MecaForet) -> bool: return x.tour == 2): fini = true; Etat.faire(id); m.plus_tard(0.5, func() -> void: Sons.jouer("resolu", global_position))

# ------------------------------------------------------------ pierres de voyage
func _main() -> void: Modele.param(corps.get_node("main"), "couleur", Color("#ff6a3c") if actif else Color("#a99ab8")); Modele.param(corps.get_node("main"), "allume", 0.6 if actif else 0.0); lumiere.light_energy = 0.9 if actif else 0.0
func invite() -> String:
	match g:
		"fleur": return "" if actif else "Réveiller la Grande Fleur"
		"moussu": return "" if fini else "Trouvé !"
		"totemt": return "" if chef.fini else "Tourner le totem"
		"course": return "" if rang >= 0 or not _conditions() else ("Refaire la course" if Etat.fait(id) else "Commencer la course")
		"voyage": return "Voyager" if actif else "Poser la main sur la pierre de voyage"
	return ""
func agir(h: Heros) -> void:
	match g:
		"fleur":
			actif = true; Etat.faire(id); h.geste = 1.0; Sons.jouer("fleur", global_position); m.secousse(0.4)
			for i in 6: m.eclaboussure(global_position + Vector3(randf_range(-2, 2), randf_range(2, 5), randf_range(-2, 2)), Color(d.c))
			create_tween().tween_method(func(x: float) -> void: k = x; _ouvre(), 0.0, 1.0, 1.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if veine: create_tween().tween_property(veine.multimesh, "visible_instance_count", veine.multimesh.instance_count, 6.0)
			var n := 0; for b in m.d.buts: n += int(Etat.fait(b[0]))
			m.hud.gain("Une Grande Fleur s'ouvre !", ("Sa sève coule vers l'Arbre-Mère. Il en reste %d." % (m.d.buts.size() - n)) if n < m.d.buts.size() else m.d.buts_finis); m.jeu.garder()
		"moussu":
			fini = true; Etat.faire(id); Sons.jouer("rire", global_position); m.eclaboussure(global_position, Color("#a5ee5a")); var n := 0; for f in Etat.faits: n += int(str(f).begins_with("moussu_"))
			m.hud.toast("Trouvé ! Un ami de Pépin rentre au village. (%d sur 5)" % n); queue_free()
		"totemt": h.geste = 0.5; chef._pousse(d.n)
		"course": rang = 0; temps = d.temps; anneau.visible = true; Sons.jouer("depart", global_position); m.hud.toast("Passe dans tous les anneaux avant la fin !")
		"voyage":
			if not actif: actif = true; Etat.faire("voyage_" + id); h.geste = 0.8; Sons.jouer("voyage", global_position); m.eclaboussure(global_position + Vector3.UP * 1.4); _main(); m.hud.gain("Pierre de voyage réveillée !", "Touche-la encore, ou ouvre la pause, pour voyager d'une pierre à l'autre."); m.jeu.garder()
			else: m.jeu.voyager()

func _physics_process(dt: float) -> void:
	t += dt; var h: Heros = m.heros
	match g:
		"fleur":
			corps.get_node("coeur").scale = Vector3.ONE * (1.0 + sin(t * 2.0) * 0.03 * k); if not actif: corps.rotation.z = sin(t * 0.9) * 0.015
		"mere":
			if Etat.fait("cerf") and k > 0.0: k = maxf(0.0, k - dt * 0.5); _teint()
		"moussu":
			corps.position.y = absf(sin(t * 4.0)) * 0.10 * maxf(0.0, sin(t * 1.1)); rire -= dt; var v := h.global_position - global_position
			if v.length() < 11.0 and rire <= 0.0: rire = 4.5; Sons.jouer("rire", global_position, 0.6)
			if v.length() < 5.0: rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), dt * 4.0)
		"totemt": _tourne(minf(1.0, dt * 9.0))
		"terreau": corps.get_node("flamme").position.y = absf(sin(t * 1.6)) * 0.08
		"course":
			corps.get_node("toile").rotation.y = sin(t * 3.0) * 0.25
			if rang >= 0:
				temps -= dt; m.hud.chrono = temps; var p: Vector3 = d.pts[rang]; anneau.global_position = p + Vector3.UP * 0.9; var suite: Vector3 = d.pts[mini(rang + 1, d.pts.size() - 1)] if rang + 1 < d.pts.size() else p + (p - Vector3(d.pts[rang - 1])); anneau.global_basis = Basis(Vector3.UP, atan2(suite.x - p.x, suite.z - p.z)) * Basis(Vector3.RIGHT, PI / 2.0) * Basis.from_scale(Vector3.ONE * (1.0 + 0.06 * sin(t * 6.0)))
				if (not m.lave or h.tortue != null) and (h.global_position + Vector3.UP * 0.7).distance_to(anneau.global_position) < 1.7:
					rang += 1; Sons.jouer("ambre", h.global_position, 1.0, 1.0 + 0.06 * rang); m.eclaboussure(anneau.global_position, Color("#ffd23f"), 10)
					if rang >= d.pts.size(): _fin_course(); Etat.faire(id); Sons.jouer("resolu", h.global_position); var sec := ceili(temps); m.hud.toast("Bravo ! Il restait %d seconde%s." % [sec, "s" if sec > 1 else ""])
				elif temps <= 0.0: _fin_course(); Sons.jouer("non", h.global_position); m.hud.toast("Trop tard ! Le fanion attend une autre course.")
func _fin_course() -> void: rang = -1; anneau.visible = false; m.hud.chrono = 0.0
