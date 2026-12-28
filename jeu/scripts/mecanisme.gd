class_name Mecanisme extends Node3D
# Tout ce qui repond au joueur : dalles, portes, ronces, vasques, yeux de cristal, oeufs, habitants, passages...
const COULEURS := {"rouge": Color("#ff4b2b"), "jaune": Color("#ffc928"), "bleue": Color("#2fb4ff")}
var m; var d: Dictionary; var g := ""; var id := ""; var portee := 0.0
var corps: Node3D; var t := randf() * 6.0; var actif := false; var fini := false; var coll: StaticBody3D; var reste := 0.0; var k := 0.0; var trajet := 0.0; var lumiere: OmniLight3D

func _solide(forme: Shape3D, y: float, couche := 1) -> void:
	coll = StaticBody3D.new(); coll.collision_layer = couche; coll.collision_mask = 0; var c := CollisionShape3D.new(); c.shape = forme; c.position.y = y; coll.add_child(c); add_child(coll)
static func boite(v: Vector3) -> BoxShape3D: var b := BoxShape3D.new(); b.size = v; return b
static func cylindre(r: float, h: float) -> CylinderShape3D: var c := CylinderShape3D.new(); c.radius = r; c.height = h; return c

func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0)
	match g:
		"source":
			add_to_group("interactif"); portee = 2.3
			var bete: bool = id in ["raptounet", "mammouton", "ptero"]
			corps = Modele.creer(id); add_child(corps); position.y += 0.35 if id == "ptero" else 0.0
			if not bete: _solide(boite(Empreintes.TOUT[id].boite), Empreintes.TOUT[id].h, 4)
			if id in ["feu", "champilampe"]: add_to_group("lumiere"); _lum(Color("#ff9a4a") if id == "feu" else Color("#6ff5e0"), 1.1, 7.0)
			if id == "feu": add_to_group("chaud")
			_marque(2.1 if id != "mammouton" else 2.4)
		"ambre": corps = Modele.creer("ambre"); add_child(corps); position.y += 0.35; if Etat.fait(id): queue_free()
		"panneau": corps = Modele.creer("menhir"); corps.scale = Vector3.ONE * 0.55; add_child(corps); _solide(cylindre(0.35, 1.6), 0.8); add_to_group("interactif"); portee = 1.9
		"pnj":
			corps = Modele.creer(d.m); corps.scale = Vector3.ONE * float(d.get("s", 1.0)); add_child(corps); _solide(cylindre(0.35, 1.3), 0.65, 4); add_to_group("interactif"); portee = 2.2
			for n in corps.get_children(): n.set_meta("p", n.position)
		"dalle": corps = Modele.creer("dalle"); add_child(corps)
		"porte": corps = Modele.creer("porte"); add_child(corps); _solide(boite(Vector3(4.2, 5, 0.6)), 2.5); if Etat.fait(id): _ouvrir(true)
		"ronces": corps = Modele.creer("ronces"); add_child(corps); _solide(boite(Vector3(4.4, 5, 0.9)), 2.5); if Etat.fait(id): queue_free()
		"fissure": corps = Modele.creer("fissure"); add_child(corps); corps.scale = Vector3(1.15, 1.1, 1.1); _solide(boite(Vector3(4.4, 5, 1.2)), 2.5); add_to_group("fissures"); if Etat.fait(id): queue_free()
		"brasero": corps = Modele.creer("brasero"); add_child(corps); _solide(cylindre(0.5, 1.1), 0.55); _lum(Color("#ff9a4a"), 1.7, 8.0); lumiere.visible = false; corps.get_node("flamme").scale = Vector3.ONE * 0.01; if Etat.fait("cercle"): actif = true
		"oeil": corps = Modele.creer("oeilcristal"); add_child(corps); _solide(cylindre(0.4, 1.5), 0.75)
		"oeuf":
			corps = Modele.creer("oeuf"); add_child(corps); _solide(cylindre(0.55, 0.9), 0.45); add_to_group("interactif"); portee = 1.9; fini = Etat.fait(id)
			if fini: corps.get_node("haut").rotation.x = -1.9
			elif d.has("cond"): visible = false; coll.collision_layer = 0
		"passage": _passage()
		"libellule":
			corps = Modele.creer("libellule"); add_child(corps); add_to_group("liable"); add_to_group("vole"); global_position = d.pts[0]
		"fresque":
			var de := Decal.new(); de.texture_albedo = load("res://images/%s.svg" % d.img); var l: float = d.l; var r: float = float(de.texture_albedo.get_height()) / de.texture_albedo.get_width(); de.size = Vector3(l, 5.0, l * r); var n := Vector3(sin(rotation.y), 0, cos(rotation.y))
			rotation = Vector3.ZERO; de.basis = Basis(n.cross(Vector3.DOWN), n, Vector3.DOWN); de.position.y = d.h; de.normal_fade = 0.25; de.upper_fade = 0.01; de.lower_fade = 0.01; de.albedo_mix = 0.92; add_child(de)
		"decor":
			corps = Modele.creer(d.m); add_child(corps); if d.has("lum"): _lum(Color(d.lum), 1.6, 8.0); corps.scale = Vector3.ONE * float(d.get("s", 1.0))
			if d.r > 0.0: _solide(cylindre(d.r, 5.0), 2.4 if d.m != "hutte" else 0.6)
	if g == "decor" and d.m == "hutte": coll.get_child(0).shape.height = 2.4

func _lum(c: Color, y: float, r: float) -> void: lumiere = OmniLight3D.new(); lumiere.position.y = y; lumiere.light_color = c; lumiere.light_energy = 1.5; lumiere.omni_range = r; add_child(lumiere)
var marque: Node3D
func _marque(y: float) -> void: # main blanche qui flotte : « on peut memoriser »
	marque = Modele.creer("main", 0.0, 0.02); marque.scale = Vector3.ONE * 0.38; marque.position.y = y; Modele.param(marque, "couleur", Color("#ff6a3c")); add_child(marque)
func _passage() -> void:
	corps = Modele.creer("porte"); corps.scale = Vector3(1.35, 1.35, 1.35); add_child(corps); corps.get_node("panneau").visible = d.mains > 0; add_to_group("interactif"); portee = 3.0
	var noir := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(4.6, 4.4); noir.mesh = q; noir.position = Vector3(0, 2.1, -0.6); var mt := StandardMaterial3D.new(); mt.albedo_color = Color("#170a22"); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; noir.material_override = mt; add_child(noir)
	_solide(boite(Vector3(6, 6, 0.8)), 3.0)
	if d.mains > 0:
		var i := 0
		for c in ["rouge", "jaune", "bleue"]:
			var h := Modele.creer("main"); h.scale = Vector3.ONE * 0.85; h.position = Vector3(-1.4 + i * 1.4, 4.9 + (0.45 if i == 1 else 0.0), 0.3); h.name = "main_" + c; add_child(h); i += 1
func invite() -> String:
	match g:
		"source":
			if d.has("cond") and not m.est_actif(d.cond): return ""
			return "" if Etat.connus.has(id) else "Poser la main : " + Empreintes.TOUT[id].nom
		"pnj": return "Parler à " + d.nom
		"panneau": return "Lire la pierre"
		"oeuf": return "" if fini or not visible else "Ouvrir l'œuf"
		"passage": return "Sortir de la grotte" if d.mains == 0 else ("Entrer dans la grotte" if Etat.mains() >= d.mains else "Regarder les trois mains")
	return ""
func agir(h: Heros) -> void:
	match g:
		"source":
			if Etat.apprendre(id):
				h.geste = 0.8; Sons.jouer("memoriser", global_position); m.eclaboussure(global_position + Vector3.UP); Etat.faire(d.get("fait", ""))
				m.hud.carte_empreinte(id)
		"pnj": m.parler(self)
		"panneau": m.hud.parler("Pierre gravée", d.txt)
		"oeuf": _oeuf(h)
		"passage":
			if Etat.mains() >= d.mains: Etat.faire("grotte_ouverte"); m.jeu.aller(d.vers)
			else: m.hud.parler("Ougo", ["Trois mains sans couleur… Il m'en faut encore %d." % (3 - Etat.mains()), "Mémé Silex disait qu'elles sont cachées dans de gros œufs."])
func _oeuf(h: Heros) -> void:
	fini = true; Etat.faire(id); Sons.jouer("oeuf", global_position)
	var w := create_tween(); w.tween_property(corps.get_node("haut"), "rotation:x", -1.9, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); m.eclaboussure(global_position + Vector3.UP * 0.8, Color("#ffe27a"))
	var don: String = d.don; var ob: Node3D
	if don.begins_with("main_"): ob = Modele.creer("main"); Modele.param(ob, "couleur", COULEURS[don.substr(5)]); Etat.faire(don); m.hud.gain("La Main %s !" % don.substr(5), "Encore %d main(s) pour ouvrir la grotte du nord." % (3 - Etat.mains()) if Etat.mains() < 3 else "Les trois mains sont réunies. La grotte du nord t'attend !")
	elif don == "ocre": ob = Modele.creer("ambre"); Modele.param(ob, "couleur", Color("#ff5533")); Etat.ocre_max += 1; m.hud.gain("Un pot d'ocre de plus !", "Tu peux garder plus de peintures à la fois.")
	elif don == "vie": ob = Modele.creer("feu"); Etat.vie_max += 1; Etat.vie = Etat.vie_max; m.hud.gain("Une flamme de vie !", "Ton feu intérieur grandit.")
	else: ob = Modele.creer("ambre"); Etat.ambres += 5; m.hud.gain("Cinq perles d'ambre !", "Mémé Silex adore l'ambre.")
	Etat.change.emit(); Sons.jouer("gagne", h.global_position); h.geste = 1.2
	m.add_child(ob); ob.global_position = h.global_position + Vector3.UP * 1.7; ob.scale = Vector3.ONE * 0.8; var y := ob.create_tween(); y.set_parallel(); y.tween_property(ob, "rotation:y", TAU, 2.2); y.tween_property(ob, "position:y", ob.position.y + 0.5, 2.2); y.chain().tween_callback(ob.queue_free)
	m.jeu.garder()

func _conditions() -> bool:
	for c in d.get("cond", []): if not m.est_actif(c): return false
	return true
func _ouvrir(vite := false) -> void:
	actif = true; coll.collision_layer = 0
	if not vite: Sons.jouer("porte", global_position); m.secousse(0.15)
	create_tween().tween_property(corps.get_node("panneau"), "position:y", -3.2, 0.01 if vite else 0.9).set_trans(Tween.TRANS_QUAD)
func casser() -> void:
	if fini: return
	fini = true; Etat.faire(id); remove_from_group("fissures"); coll.collision_layer = 0; Sons.jouer("casse", global_position)
	for i in 5: m.eclaboussure(global_position + Vector3(randf_range(-1, 1), randf_range(0.5, 3), randf_range(-1, 1)), Color("#d88a5a"))
	corps.visible = false; get_tree().create_timer(0.5).timeout.connect(queue_free)

func _physics_process(dt: float) -> void:
	t += dt; var h: Heros = m.heros
	match g:
		"source":
			var su: bool = Etat.connus.has(id); if marque: marque.visible = not su and invite() != ""; marque.rotation.y = -rotation.y + sin(t * 1.5) * 0.4; marque.position.y = (2.4 if id == "mammouton" else 1.7) + sin(t * 2.5) * 0.08
			if id in ["raptounet", "mammouton"]:
				corps.position.y = absf(sin(t * 2.2)) * 0.05; corps.get_node("tete").rotation.z = sin(t * 1.3) * 0.12
				if su: var v := h.global_position - global_position; if v.length() < 7.0: rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), dt * 3.0)
			if id == "ptero": corps.position.y = sin(t * 2) * 0.1; corps.get_node("aileG").rotation.z = sin(t * 3) * 0.35; corps.get_node("aileD").rotation.z = -sin(t * 3) * 0.35
			if id == "feu": corps.get_node("flamme").scale.y = 1.0 + sin(t * 9) * 0.15; corps.get_node("flamme").rotation.y = t
		"ambre":
			corps.rotation.y = t * 2.0; corps.position.y = sin(t * 2.4) * 0.08
			if not fini and h.global_position.distance_to(global_position - Vector3.UP * 0.4) < 1.15: fini = true; Etat.ambres += 1; Etat.faire(id); Sons.jouer("ambre", global_position); m.eclaboussure(global_position, Color("#ffc23a")); queue_free()
		"pnj":
			var v := h.global_position - global_position
			if v.length() < 5.0: rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), dt * 4.0)
			corps.get_node("tete").position = corps.get_node("tete").get_meta("p") + Vector3(0, sin(t * 2.2) * 0.025, 0); corps.get_node("brasG").rotation.x = sin(t * 1.6) * 0.15; corps.get_node("brasD").rotation.z = sin(t * 1.9) * 0.12
			if d.m == "pip": corps.position.y = absf(sin(t * 4.0)) * (0.12 if Etat.fait("boulette") else 0.03)
		"dalle":
			var ok := h.au_sol and _sur(h.global_position)
			if not ok: for o in get_tree().get_nodes_in_group("poids"): if _sur(o.global_position): ok = true; break
			if ok != actif: actif = ok; m.etats[id] = ok; Sons.jouer("dalle", global_position, 1.0 if ok else 0.6)
			var p: Node3D = corps.get_node("plateau"); p.position.y = lerpf(p.position.y, -0.13 if actif else 0.0, dt * 14.0)
		"porte":
			if actif and not d.get("tenue", true) and not _conditions() and absf((h.global_position - global_position).dot(global_transform.basis.z)) > 1.2: actif = false; coll.collision_layer = 1; Sons.jouer("porte", global_position); create_tween().tween_property(corps.get_node("panneau"), "position:y", 0.0, 0.4)
			elif not actif and _conditions(): _ouvrir(); if d.get("tenue", true): Etat.faire(id); Sons.jouer("resolu", global_position)
		"ronces":
			if not fini:
				for f in get_tree().get_nodes_in_group("chaud"): if f.global_position.distance_to(global_position) < 2.9 and absf((f.global_position - global_position).dot(global_transform.basis.x)) < 2.4: fini = true
				if fini: Sons.jouer("feu", global_position); reste = 1.4
			elif reste > 0.0:
				reste -= dt; Modele.param(corps, "couleur", Color(1, 0.4, 0.2).lerp(Color(0.1, 0.05, 0.1), 1.0 - reste / 1.4)); corps.scale = Vector3(1, maxf(reste / 1.4, 0.05), 1); k += dt
				if k > 0.08: k = 0.0; m.eclaboussure(global_position + Vector3(randf_range(-1.5, 1.5), randf_range(0.3, 2.5), randf_range(-1.5, 1.5)), Color("#ff8a2a"))
				if reste <= 0.0: Etat.faire(id); Sons.jouer("resolu", global_position); queue_free()
		"brasero":
			if not actif:
				for f in get_tree().get_nodes_in_group("chaud"): if f.global_position.distance_to(global_position) < 1.9: actif = true; reste = 22.0; Sons.jouer("feu", global_position); break
			elif not Etat.fait("cercle"):
				reste -= dt; if reste <= 0.0: actif = false
				if m.etats.get("v1") and m.etats.get("v2") and m.etats.get("v3") and m.etats.get("v4"): Etat.faire("cercle"); Sons.jouer("resolu", global_position)
			m.etats[id] = actif; lumiere.visible = actif; var s := (0.45 + 0.55 * clampf(reste / 12.0, 0, 1) if not Etat.fait("cercle") else 1.0) if actif else 0.01; var f: Node3D = corps.get_node("flamme"); f.scale = f.scale.lerp(Vector3(s, s * (1.0 + sin(t * 9.0) * 0.15), s), dt * 8.0); f.rotation.y = t
		"oeil":
			var ok := false
			for l in get_tree().get_nodes_in_group("lumiere"): if l.global_position.distance_to(global_position) < 3.4: ok = true; break
			if Etat.fait("pg1"): ok = true
			if ok != actif: actif = ok; m.etats[id] = ok; Sons.jouer("dalle" if ok else "non", global_position)
			corps.get_node("paupiere").rotation.x = lerpf(corps.get_node("paupiere").rotation.x, -2.2 if actif else 0.0, dt * 6.0)
		"oeuf":
			if not visible and _conditions(): visible = true; coll.collision_layer = 1; Modele.pop(corps); Sons.jouer("resolu", global_position); m.eclaboussure(global_position + Vector3.UP, Color("#ffe27a"))
			if not fini and visible: corps.rotation.z = sin(t * 14.0) * 0.05 * maxf(0.0, sin(t * 1.3))
		"passage":
			if d.mains > 0:
				for c in COULEURS: var o: Node3D = get_node("main_" + c); Modele.param(o, "couleur", COULEURS[c] if Etat.fait("main_" + c) else Color("#c9c2dc"))
				if Etat.mains() >= 3: var p: Node3D = corps.get_node("panneau"); p.position.y = lerpf(p.position.y, -3.4, dt * 0.8)
		"libellule":
			var pts: Array = d.pts; var n := pts.size(); var i := int(trajet) % n; var a: Vector3 = pts[i]; var b: Vector3 = pts[(i + 1) % n]
			if reste > 0.0: reste -= dt
			else:
				trajet += dt * 3.4 / a.distance_to(b)
				if int(trajet) % n != i: trajet = float(int(trajet) % n); reste = 3.0 if int(trajet) == 0 else (2.0 if int(trajet) == 3 else 0.0)
			i = int(trajet) % n; a = pts[i]; b = pts[(i + 1) % n]; global_position = a.lerp(b, fposmod(trajet, 1.0)) + Vector3.UP * sin(t * 2.0) * 0.12
			rotation.y = lerp_angle(rotation.y, atan2(b.x - a.x, b.z - a.z), dt * 3.0); corps.get_node("aileG").rotation.z = sin(t * 40.0) * 0.35; corps.get_node("aileD").rotation.z = -sin(t * 40.0) * 0.35
func _sur(p: Vector3) -> bool: var v := p - global_position; return absf(v.y) < 0.8 and Vector2(v.x, v.z).length() < 1.05
