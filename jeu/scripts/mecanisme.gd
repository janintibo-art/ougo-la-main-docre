class_name Mecanisme extends Node3D
# Tout ce qui repond au joueur : dalles, portes, ronces, vasques, yeux de cristal, oeufs, habitants, passages...
const COULEURS := {"rouge": Color("#ff4b2b"), "jaune": Color("#ffc928"), "bleue": Color("#2fb4ff")}
var m; var d: Dictionary; var g := ""; var id := ""; var portee := 0.0
var visage: Visage; var corps: Node3D; var t := randf() * 6.0; var actif := false; var fini := false; var coll: StaticBody3D; var reste := 0.0; var k := 0.0; var trajet := 0.0; var lumiere: OmniLight3D

func _solide(forme: Shape3D, y: float, couche := 1) -> void:
	coll = StaticBody3D.new(); coll.collision_layer = couche; coll.collision_mask = 0; var c := CollisionShape3D.new(); c.shape = forme; c.position.y = y; coll.add_child(c); add_child(coll)
	if g != "barriere" and (forme is BoxShape3D and forme.size.y > 4.5 and maxf(forme.size.x, forme.size.z) > 3.0): coll.set_meta("mur", true)   # la vue ne passe pas derriere
static func boite(v: Vector3) -> BoxShape3D: var b := BoxShape3D.new(); b.size = v; return b
static func cylindre(r: float, h: float) -> CylinderShape3D: var c := CylinderShape3D.new(); c.radius = r; c.height = h; return c

func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0)
	match g:
		"source":
			add_to_group("interactif"); portee = 2.3 if id not in ["tortue", "nautile"] else 3.4
			var bete: bool = id in ["raptounet", "mammouton", "ptero", "luciole", "chouette", "bulle"]
			corps = Modele.creer(id); add_child(corps); position.y += {"ptero": 0.35, "luciole": 1.1, "chouette": 0.9}.get(id, 0.0)
			if not bete: _solide(boite(Empreintes.TOUT[id].boite), Empreintes.TOUT[id].h, 4)
			if id in ["feu", "champilampe", "luciole"]: add_to_group("lumiere"); _lum(Color({"feu": "#ff9a4a", "champilampe": "#6ff5e0", "luciole": "#f4ff9a"}[id]), 1.1 if id != "luciole" else 0.1, 7.0)
			if id == "feu": add_to_group("chaud")
			_marque(2.1 if id != "mammouton" else 2.4)
		"ambre": corps = Modele.creer("ambre"); add_child(corps); position.y += 0.35; if Etat.fait(id): queue_free()
		"panneau": corps = Modele.creer("menhir"); corps.scale = Vector3.ONE * 0.55; add_child(corps); _solide(cylindre(0.35, 1.6), 0.8); add_to_group("interactif"); portee = 1.9
		"pnj":
			corps = Modele.creer(d.m); corps.scale = Vector3.ONE * float(d.get("s", 1.0)); add_child(corps); _solide(cylindre(0.35, 1.3), 0.65, 4); add_to_group("interactif"); portee = 2.2; if d.has("bain") and Etat.fait("ronron"): position = d.bain; position.y = m.hauteur(position.x, position.z) + 0.05; portee = 3.6   # les bains fument de nouveau
			for n in corps.get_children(): n.set_meta("p", n.position)
			visage = Visage.poser(corps, d.m)
		"dalle": corps = Modele.creer("dalle"); add_child(corps); corps.scale = Vector3.ONE * float(d.get("s", 1.0))
		"porte": corps = Modele.creer("porte"); add_child(corps); _solide(boite(Vector3(4.2, 14, 0.6)), 7.0); if Etat.fait(id): _ouvrir(true)
		"ronces": corps = Modele.creer("ronces"); add_child(corps); add_to_group("brulables"); _solide(boite(Vector3(4.4, 14, 0.9)), 7.0); if Etat.fait(id): queue_free()
		"fissure": corps = Modele.creer("fissure"); add_child(corps); corps.scale = Vector3(1.15, 1.1, 1.1); _solide(boite(Vector3(4.4, 14, 1.2)), 7.0); add_to_group("fissures"); if Etat.fait(id): queue_free()
		"brasero": corps = Modele.creer("brasero"); add_child(corps); add_to_group("brulables"); _solide(cylindre(0.5, 1.1), 0.55); _lum(Color("#ff9a4a"), 1.7, 8.0); lumiere.visible = false; corps.get_node("flamme").scale = Vector3.ONE * 0.01; if Etat.fait(d.get("fait", "cercle")): actif = true
		"oeil": corps = Modele.creer("oeilcristal"); add_child(corps); _solide(cylindre(0.4, 1.5), 0.75)
		"oeuf":
			corps = Modele.creer("oeuf"); add_child(corps); _solide(cylindre(0.55, 0.9), 0.45); add_to_group("interactif"); portee = 1.9; fini = Etat.fait(id)
			if fini: corps.get_node("haut").rotation.x = -1.9
			elif d.has("cond"): visible = false; coll.collision_layer = 0
		"passage": _passage()
		"libellule":
			corps = Modele.creer("libellule"); add_child(corps); add_to_group("liable"); add_to_group("vole"); add_to_group("libellules"); global_position = d.pts[0]; reste = 3.0
		"fresque":
			var de := Decal.new(); de.texture_albedo = load("res://images/%s.svg" % d.img); var l: float = d.l; var r: float = float(de.texture_albedo.get_height()) / de.texture_albedo.get_width(); de.size = Vector3(l, 5.0, l * r); var n := Vector3(sin(rotation.y), 0, cos(rotation.y))
			rotation = Vector3.ZERO; de.basis = Basis(n.cross(Vector3.DOWN), n, Vector3.DOWN); de.position.y = d.h; de.normal_fade = 0.25; de.upper_fade = 0.01; de.lower_fade = 0.01; de.albedo_mix = 0.92; add_child(de)
		"decor":
			corps = Modele.creer(d.m, 0.0, 0.006 if d.m == "poils" else 0.016); if d.m in ["defenses", "tronccouche"]: Modele.effacable(corps, 0.016 if d.m == "defenses" else 0.03)
			add_child(corps); if d.has("lum"): _lum(Color(d.lum), d.get("lum_y", 1.6), 8.0);
			if d.m == "lampeorage": Modele.param(corps, "allume", 0.55)
			corps.scale = Vector3.ONE * float(d.get("s", 1.0))
			if d.has("c"): Modele.param(corps, "couleur", Color(d.c))
			if d.r > 0.0: _solide(cylindre(d.r, 5.0), 2.4 if d.m != "hutte" else 0.6)
			if d.has("b"): _solide(boite(d.b), -d.b.y / 2.0)
		"ammonite": corps = Modele.creer("ammonite"); add_child(corps); _solide(cylindre(0.6, 1.7), 0.85); add_to_group("interactif"); portee = 2.1; _lum(Color("#ffb38a"), 1.5, 4.0)
		"dormeur":
			corps = Modele.creer("dormeur"); add_child(corps); var c := CylinderShape3D.new(); c.radius = 1.34; c.height = 0.24; _solide(c, -0.12); coll.collision_layer = 0; corps.get_node("chapeau").scale = Vector3(0.05, 0.3, 0.05); corps.get_node("chapeau").visible = false
			var tige := CollisionShape3D.new(); tige.shape = cylindre(0.2, 4.0); tige.position.y = -2.7; var st := StaticBody3D.new(); st.collision_layer = 32; st.collision_mask = 0; st.add_child(tige); add_child(st)
		"lampe":
			corps = Modele.creer("grandlampe", 0.0, 0.03); add_child(corps); _solide(cylindre(1.0, 6.0), 3.0); add_to_group("interactif"); portee = 3.6; actif = Etat.fait(id)
			for n in ["chapeau"]: Modele.param(corps.get_node(n), "couleur", Color(d.c))
			_lum(Color(d.c).lerp(Color.WHITE, 0.25), 4.4, 24.0); lumiere.light_energy = 2.2; k = 1.0 if actif else 0.0; _briller()
		"rainette": corps = Modele.creer("rainette"); add_child(corps); add_to_group("interactif"); portee = 1.7; if Etat.fait(id): queue_free()
		"chorale":
			fini = Etat.fait(id)
			for i in 4:
				var c := Mecanisme.new(); c.m = m; c.d = {"g": "chanteuse", "id": id + str(i), "n": i}; c.chef = self; var a := PI * (0.18 + 0.213 * i); c.position = Vector3(cos(a) * 3.4, 0, -sin(a) * 3.4); c.position.y = m.hauteur(global_position.x + c.position.x, global_position.z + c.position.z) - global_position.y; add_child(c); choeur.append(c)
		"chanteuse": corps = Modele.creer("chanteuse"); add_child(corps); corps.rotation.y = atan2(-position.x, -position.z); _solide(cylindre(0.55, 1.4), 0.7); add_to_group("interactif"); portee = 1.8; Modele.param(corps.get_node("corps"), "couleur", CHOEUR[d.n]); Modele.param(corps.get_node("gorge"), "couleur", CHOEUR[d.n].lerp(Color.WHITE, 0.45))
	if g == "decor" and d.m == "hutte": coll.get_child(0).shape.height = 2.4

var choeur: Array = []; var chef: Mecanisme; var air: Array = []; var ecoute := false; var chanson := 0.0
const CHOEUR := [Color("#ff6f7d"), Color("#ffc93c"), Color("#4fe0a0"), Color("#6aa8ff")]
const MELODIE := [0, 2, 1, 3, 2]
func _briller() -> void: Modele.param(corps, "pale", 1.0 - k); Modele.param(corps.get_node("chapeau"), "allume", 0.75 * k); Modele.param(corps.get_node("points"), "allume", 0.9 * k); lumiere.visible = k > 0.02; lumiere.light_energy = 2.2 * k; corps.get_node("dort").visible = k < 0.5; corps.get_node("eveil").visible = k >= 0.5
func _lum(c: Color, y: float, r: float) -> void: lumiere = OmniLight3D.new(); lumiere.position.y = y; lumiere.light_color = c; lumiere.light_energy = 1.5; lumiere.omni_range = r; add_child(lumiere); Modele.lampe(lumiere)
var marque: Node3D
func _marque(y: float) -> void: # main blanche qui flotte : « on peut memoriser »
	marque = Modele.creer("main", 0.0, 0.02); marque.scale = Vector3.ONE * 0.38; marque.position.y = y; Modele.param(marque, "couleur", Color("#ff6a3c")); add_child(marque)
static func arc(e: float) -> ArrayMesh:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var b := func(i: int) -> Vector3: var a := PI * i / 20.0; return Vector3(cos(a) * 1.95, sin(a) * 4.15, 0) * e
	for i in 20: for q in [Vector3.ZERO, b.call(i + 1), b.call(i)]: s.add_vertex(q)
	return s.commit()
func _passage() -> void:
	var e: float = d.get("s", 1.35); corps = Modele.creer("porte"); corps.scale = Vector3.ONE * e; add_child(corps); corps.get_node("panneau").visible = d.mains > 0 or not _conditions(); add_to_group("interactif"); portee = 3.0
	var noir := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(4.6, 4.4) * e / 1.35; noir.mesh = q; noir.position = Vector3(0, 2.1 * e / 1.35, -0.6); var mt := StandardMaterial3D.new(); mt.albedo_color = Color("#170a22"); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; noir.material_override = mt; add_child(noir)
	if d.get("arc", false): noir.mesh = arc(e / 1.35); noir.position = Vector3(0, 0, 0.12); mt.cull_mode = BaseMaterial3D.CULL_DISABLED   # posee devant un talus bas : le noir suit les defenses, et le talus ne le coupe pas
	if d.has("s"): var fond: float = d.get("fond", 0.8); _solide(boite(Vector3(6, 6, fond)), 3.0); coll.position.z = 0.4 - fond * 0.5   # fond : ce qu'il faut pour toucher la falaise, sinon on tombe derriere
	else: _solide(boite(Vector3(6, 7, 3)), 3.5); coll.position.z = -1.1   # epaisse : pas de fente entre la porte et le massif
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
		"passage": return (d.entrer if _conditions() else "Regarder la porte") if d.mains == 0 else ("Entrer dans la grotte" if Etat.mains() >= d.mains else "Regarder les trois mains")
		"ammonite": return "Écouter la coquille" if fini or _gardienne_calme() else "Souffler dans l'ammonite"
		"lampe": return "" if actif else "Réveiller le Grand Champilampe"
		"rainette": return "" if fini else "Prendre la rainette perdue"
		"chanteuse": return "" if chef.fini or chef.air.size() > 0 else "Faire chanter"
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
			if d.mains == 0:
				if _conditions() and d.has("noye") and m.eau > global_position.y + 0.3: m.hud.parler("Ougo", d.noye)
				elif _conditions(): m.jeu.aller(d.vers, d.get("arrive"), d.get("cap", PI))
				else: m.hud.parler("Ougo", d.sans)
			elif Etat.mains() >= d.mains: Etat.faire("grotte_ouverte"); m.jeu.aller(d.vers)
			else: m.hud.parler("Ougo", ["Trois mains sans couleur… Il m'en faut encore %d." % (3 - Etat.mains()), "Mémé Silex disait qu'elles sont cachées dans de gros œufs."])
		"ammonite":
			if _gardienne_calme(): m.hud.parler("Ougo", ["Chut… La Salamandre se repose."]); return
			if fini: m.hud.parler("Ougo", ["Elle est toute penchée, elle n'a plus de souffle.", "Essayons une autre coquille."]); return
			if not _reveillee(): m.hud.parler("Ougo", d.get("sans", ["Fff… Rien. Elle dort."])); return
			h.geste = 0.8; Sons.jouer("corne", global_position); reste = 1.2; m.eclaboussure(global_position + Vector3.UP * 1.6, Color("#ffd8c0"))
			if d.has("arene"): m.boss.souffle(self)
			else: m.maree(not m.basse); m.hud.toast("L'eau du marais descend…" if m.basse else "L'eau du marais remonte…")
		"lampe":
			actif = true; Etat.faire(id); h.geste = 1.0; Sons.jouer("lampe", global_position); m.secousse(0.4)
			for i in 6: m.eclaboussure(global_position + Vector3(randf_range(-3, 3), randf_range(3, 7), randf_range(-3, 3)), Color(d.c))
			create_tween().tween_method(func(x: float) -> void: k = x; _briller(), 0.0, 1.0, 1.6).set_trans(Tween.TRANS_BACK)
			var n := 0; for b in m.d.buts: n += int(Etat.fait(b[0]))
			m.hud.gain("Un Grand Champilampe se réveille !", "Il en reste %d à réveiller." % (m.d.buts.size() - n) if n < m.d.buts.size() else m.d.buts_finis); m.jeu.garder()
		"rainette":
			fini = true; Etat.faire(id); Sons.jouer("croa", global_position); m.eclaboussure(global_position, Color("#ff9ad8")); var n := 0; for f in Etat.faits: n += int(str(f).begins_with("rainette_"))
			m.hud.toast("Une rainette de Floc ! (%d sur 5)" % n); queue_free()
		"chanteuse": chef.note(d.n)
# ------------------------------------------------------------ la chorale : ecouter puis refaire l'air
func note(i: int) -> void:
	if not ecoute: ecoute = true; k = 0.0; air = MELODIE.duplicate(); reste = 0.9; m.hud.toast("Écoute bien, puis refais le même air."); return
	choeur[i].chanter()
	if MELODIE[int(k)] != i: ecoute = false; get_tree().create_timer(0.5).timeout.connect(func() -> void: Sons.jouer("non", global_position)); m.hud.toast("Raté ! Touche une chanteuse pour réécouter."); return
	k += 1.0
	if int(k) >= MELODIE.size(): fini = true; Etat.faire(id); get_tree().create_timer(0.6).timeout.connect(func() -> void: Sons.jouer("gagne", global_position)); for c in choeur: c.chanson = 1.6
func chanter() -> void: chanson = 0.55; Sons.jouer("note", global_position, 1.0, [1.0, 1.1892, 1.4983, 1.7818][d.n]); m.eclaboussure(global_position + Vector3.UP * 1.6, CHOEUR[d.n], 5)
func _gardienne_calme() -> bool: return d.has("arene") and m.boss.fini
func _reveillee() -> bool:
	if not _conditions(): return false
	if d.has("arene") and m.boss.coups > 0 and not _eclairee(3.4): return false
	return true
func _eclairee(r: float) -> bool:
	for l in get_tree().get_nodes_in_group("lumiere"): if l.global_position.distance_to(global_position) < r: return true
	return false
func _oeuf(h: Heros) -> void:
	fini = true; Etat.faire(id); Sons.jouer("oeuf", global_position)
	var w := create_tween(); w.tween_property(corps.get_node("haut"), "rotation:x", -1.9, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); m.eclaboussure(global_position + Vector3.UP * 0.8, Color("#ffe27a"))
	var don: String = d.don; var ob: Node3D
	if don.begins_with("main_"): ob = Modele.creer("main"); Modele.param(ob, "couleur", COULEURS[don.substr(5)]); Etat.faire(don); m.hud.gain("La Main %s !" % don.substr(5), ("Encore une main pour ouvrir la grotte du nord." if Etat.mains() == 2 else "Encore deux mains pour ouvrir la grotte du nord.") if Etat.mains() < 3 else "Les trois mains sont réunies. La grotte du nord t'attend !")
	elif don == "ocre": ob = Modele.creer("ambre"); Modele.param(ob, "couleur", Color("#ff5533")); Etat.ocre_max += 1; m.hud.gain("Un pot d'ocre de plus !", "Tu peux garder plus de peintures à la fois.")
	elif don == "vie": ob = Modele.creer("feu"); Etat.vie_max += 1; Etat.vie = Etat.vie_max; m.hud.gain("Une flamme de vie !", "Ton feu intérieur grandit.")
	else: ob = Modele.creer("ambre"); Etat.ambres += 5; m.hud.gain("Cinq perles d'ambre !", "Dans chaque village, quelqu'un adore l'ambre.")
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
func bruler() -> void: # un piment vient d'eclater tout pres
	if g == "ronces" and not fini: fini = true; Sons.jouer("feu", global_position); reste = 1.4
	elif g == "brasero" and not actif: actif = true; reste = 22.0; Sons.jouer("feu", global_position)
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
			if id == "luciole": corps.position = Vector3(sin(t * 0.9) * 0.4, sin(t * 2.1) * 0.15, cos(t * 0.7) * 0.4); corps.rotation.y = t * 0.6; corps.get_node("aileG").rotation.z = sin(t * 38.0) * 0.4; corps.get_node("aileD").rotation.z = -sin(t * 38.0) * 0.4
			if id == "bulle": corps.position.y = 0.25 + sin(t * 1.4) * 0.12; corps.get_node("poisson").rotation.y = sin(t * 0.8) * 0.9
			if id == "nautile": global_position.y = m.eau + sin(t * 1.5) * 0.03; corps.rotation.x = sin(t * 1.2) * 0.03
			if id == "filant": global_position.y = maxf(m.eau, m.hauteur(global_position.x, global_position.z)) + 0.02 + sin(t * 1.6) * 0.02
			if id == "grenouille": corps.get_node("corps").position.y = 0.3 + absf(sin(t * 2.6)) * 0.05; if fmod(t, 6.0) < dt: Sons.jouer("croa", global_position, 0.35)
			if id == "ptero": corps.position.y = sin(t * 2) * 0.1; corps.get_node("aileG").rotation.z = sin(t * 3) * 0.35; corps.get_node("aileD").rotation.z = -sin(t * 3) * 0.35
			if id == "chouette": corps.position.y = sin(t * 2.4) * 0.08; corps.get_node("aileG").rotation.z = sin(t * 7.0) * 0.4; corps.get_node("aileD").rotation.z = -sin(t * 7.0) * 0.4; corps.get_node("tete").rotation.y = sin(t * 0.9) * 0.9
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
			if not ok: for o in get_tree().get_nodes_in_group("poids"): if _sur(o.global_position) and (global_position.y > m.eau - 0.3 or absf(o.global_position.y - global_position.y) < 0.3): ok = true; break   # sous l'eau, ce qui flotte au-dessus ne pese pas
			if d.has("poids"): # une dalle tres dure : il y faut du vraiment lourd
				var n := int(h.au_sol and _sur(h.global_position)); for o in get_tree().get_nodes_in_group("poids"): if _sur(o.global_position): n += o.poids() if o is ObjetPlateau else 1
				ok = n >= int(d.poids)
			if ok != actif: actif = ok; m.etats[id] = ok; Sons.jouer("dalle", global_position, 1.0 if ok else 0.6); if ok and d.has("fait") and not Etat.fait(d.fait): Etat.faire(d.fait); Sons.jouer("resolu", global_position); m.jeu.garder()
			var p: Node3D = corps.get_node("plateau"); p.position.y = lerpf(p.position.y, -0.13 if actif else 0.0, dt * 14.0)
		"porte":
			var ouvre := _conditions() or Etat.fait(d.get("libre", ""))
			if actif and not d.get("tenue", true) and not ouvre and absf((h.global_position - global_position).dot(global_transform.basis.z)) > 1.2: actif = false; coll.collision_layer = 1; Sons.jouer("porte", global_position); create_tween().tween_property(corps.get_node("panneau"), "position:y", 0.0, 0.4)
			elif not actif and ouvre: _ouvrir(); if d.get("tenue", true): Etat.faire(id); m.jeu.garder(); Sons.jouer("resolu", global_position)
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
				for f in get_tree().get_nodes_in_group("chaud"): if f.global_position.distance_to(global_position) < (3.2 if m.lave else float(d.get("loin", 1.9))): actif = true; reste = 22.0; Sons.jouer("feu", global_position); break
			elif not Etat.fait(d.get("fait", "cercle")):
				reste -= dt; if reste <= 0.0: actif = false
				if d.get("cercle", ["v1", "v2", "v3", "v4"]).all(func(v: String) -> bool: return m.etats.get(v, false)): Etat.faire(d.get("fait", "cercle")); Sons.jouer("resolu", global_position)
			m.etats[id] = actif; lumiere.visible = actif; var s := (0.45 + 0.55 * clampf(reste / 12.0, 0, 1) if not Etat.fait(d.get("fait", "cercle")) else 1.0) if actif else 0.01; var f: Node3D = corps.get_node("flamme"); f.scale = f.scale.lerp(Vector3(s, s * (1.0 + sin(t * 9.0) * 0.15), s), dt * 8.0); f.rotation.y = t
		"oeil":
			var ok := _eclairee(d.get("lum", 4.0)) or Etat.fait(d.get("fait", "pg1"))
			if ok != actif: actif = ok; m.etats[id] = ok; Sons.jouer("dalle" if ok else "non", global_position); if ok and d.get("garde", false): Etat.faire(d.fait); Sons.jouer("resolu", global_position); m.jeu.garder()
			corps.get_node("paupiere").rotation.x = lerpf(corps.get_node("paupiere").rotation.x, -2.2 if actif else 0.0, dt * 6.0)
		"oeuf":
			if not visible and _conditions(): visible = true; coll.collision_layer = 1; Modele.pop(corps); Sons.jouer("resolu", global_position); m.eclaboussure(global_position + Vector3.UP, Color("#ffe27a"))
			if not fini and visible: corps.rotation.z = sin(t * 14.0) * 0.05 * maxf(0.0, sin(t * 1.3))
		"ammonite":
			reste = maxf(0.0, reste - dt); var su := _reveillee() and not fini; k = lerpf(k, 1.0 if su else 0.0, dt * 4.0); lumiere.light_energy = 1.4 * k; Modele.param(corps.get_node("coquille"), "pale", 0.85 * (1.0 - k)); Modele.param(corps.get_node("coquille"), "allume", 0.12 * k + 0.5 * reste)
			corps.rotation.z = lerpf(corps.rotation.z, 0.85 if fini else 0.0, dt * 4.0); if fini: Modele.param(corps.get_node("coquille"), "couleur", Color("#8d84a8"))
			else: Modele.param(corps.get_node("coquille"), "couleur", Color.WHITE)
			var e := 1.0 + sin(reste * 24.0) * 0.12 * reste + sin(t * 2.0) * 0.015; corps.get_node("coquille").scale = Vector3(e, 2.0 - e, e)
		"dormeur":
			var ok := _eclairee(d.get("lum", 4.4))
			if ok: reste = 0.7
			else: reste = maxf(0.0, reste - dt)
			ok = reste > 0.0
			if ok != actif: actif = ok; coll.collision_layer = 1 if ok else 0; Sons.jouer("dormeur", global_position, 0.7, 1.0 if ok else 0.8)
			k = move_toward(k, 1.0 if actif else 0.0, dt * 5.0); var c: Node3D = corps.get_node("chapeau"); var f: Node3D = corps.get_node("ferme"); c.visible = k > 0.03; f.visible = k < 0.6
			var e := maxf(0.05, k * (1.0 + sin(k * PI) * 0.25)); c.scale = Vector3(e, lerpf(0.3, 1.0, k), e); f.scale = Vector3.ONE * maxf(0.05, 1.0 - k); Modele.param(c, "allume", 0.4 * k); f.rotation.z = sin(t * 1.5) * 0.06
		"lampe": corps.get_node("chapeau").position.y = 5.6 + sin(t * 1.2) * 0.06; corps.get_node("points").position.y = corps.get_node("chapeau").position.y; if not actif: corps.rotation.z = sin(t * 0.9) * 0.012
		"rainette": corps.position.y = absf(sin(t * 3.0)) * 0.16 * maxf(0.0, sin(t * 0.8)); var v := h.global_position - global_position; if v.length() < 6.0: rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), dt * 4.0)
		"chorale":
			if not air.is_empty():
				reste -= dt
				if reste <= 0.0: choeur[air.pop_front()].chanter(); reste = 0.75
		"chanteuse": chanson = maxf(0.0, chanson - dt); var e := 1.0 + 0.9 * sin(clampf(chanson / 0.55, 0.0, 1.0) * PI) if chanson <= 0.55 else 1.6 + sin(t * 20.0) * 0.3; corps.get_node("gorge").scale = Vector3.ONE * e; corps.get_node("corps").position.y = 0.5 + sin(t * 2.0 + d.n) * 0.02 + 0.06 * (e - 1.0)
		"decor":
			if d.get("flotte", false): global_position.y = m.eau + float(d.get("h", 0.0))
		"passage":
			if d.has("cond") and d.mains == 0 and corps.get_node("panneau").visible and _conditions(): var p: Node3D = corps.get_node("panneau"); p.position.y = lerpf(p.position.y, -3.4, dt * 0.9); p.visible = p.position.y > -3.3
			if d.mains > 0:
				for c in COULEURS: var o: Node3D = get_node("main_" + c); Modele.param(o, "couleur", COULEURS[c] if Etat.fait("main_" + c) else Color("#c9c2dc"))
				if Etat.mains() >= 3: var p: Node3D = corps.get_node("panneau"); p.position.y = lerpf(p.position.y, -3.4, dt * 0.8)
		"libellule":
			var pts: Array = d.pts; var n := pts.size(); var i := int(trajet) % n; var a: Vector3 = pts[i]; var b: Vector3 = pts[(i + 1) % n]
			if reste > 0.0:
				var attend: bool = int(trajet) == 0 and not m.heros.inverse and (m.heros.lie == self or m.heros.global_position.distance_to(global_position) < 7.0)   # en bas, elle attend qu'Ougo se decide
				reste = maxf(reste - dt, 0.8 if attend else 0.0)
			else:
				trajet += dt * 3.4 / a.distance_to(b)
				if int(trajet) % n != i: trajet = float(int(trajet) % n); reste = 3.0 if int(trajet) == 0 else (2.0 if int(trajet) == 3 else 0.0)
			i = int(trajet) % n; a = pts[i]; b = pts[(i + 1) % n]; global_position = a.lerp(b, fposmod(trajet, 1.0)) + Vector3.UP * sin(t * 2.0) * 0.12
			rotation.y = lerp_angle(rotation.y, atan2(b.x - a.x, b.z - a.z), dt * 3.0); corps.get_node("aileG").rotation.z = sin(t * 40.0) * 0.35; corps.get_node("aileD").rotation.z = -sin(t * 40.0) * 0.35
func _sur(p: Vector3) -> bool: var v := p - global_position; return absf(v.y) < 0.8 and Vector2(v.x, v.z).length() < (1.05 if not d.has("s") else 0.68)
