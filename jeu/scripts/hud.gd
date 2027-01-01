class_name Hud extends Control
# Tout l'affichage dessine : vie, ocre, empreinte choisie, dialogues, menus, roue, carte. Sert aussi de panneau en VR.
const ENCRE := Color("#2b1220"); const PEAU := Color("#ffe6bf"); const OCRE := Color("#e8501f"); const JAUNE := Color("#ffc23a")
const TERRES := ["vallee", "marais", "foret", "toundra", "volcan", "desert", "falaises", "archipel", "plateau", "coeur"]   # celles qu'on peut visiter, dans l'ordre du plan
const PLAN := [["Vallée des Fougères", 0.50, 0.66, "#ff9a5c"], ["Marais aux Champilampes", 0.20, 0.72, "#3ce0c8"], ["Forêt des Arbres-Dragons", 0.80, 0.72, "#2cc79b"], ["Toundra des Mammoutons", 0.50, 0.42, "#a5b8ff"], ["Volcan Ronron", 0.80, 0.30, "#ff5b3a"], ["Désert des Os qui chantent", 0.84, 0.51, "#ffd166"], ["Falaises des Ptéroplumes", 0.17, 0.50, "#ff8ab0"], ["Archipel des Coquilles", 0.50, 0.90, "#2fb4ff"], ["Plateau des Géants", 0.22, 0.27, "#b98cff"], ["Le Cœur du Blanc", 0.51, 0.14, "#ffffff"]]
var jeu; var police: FontVariation; var icones := {}; var t := 0.0
var lignes: Array = []; var qui := ""; var lettre := 0.0; var apres := Callable()
var avis := ""; var avis_t := 0.0; var g1 := ""; var g2 := ""; var g_t := 0.0; var g_id := ""; var g_d := 5.0
var menu := {}; var sel := 0; var zones: Array = []; var ecran := ""   # "", menu, roue, carte
var chrono := 0.0; var compte := ""; var degage := false; var voile := 0.0; var cartes := {}; var vr := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_preset(PRESET_FULL_RECT); process_mode = PROCESS_MODE_ALWAYS; mouse_filter = MOUSE_FILTER_IGNORE
	police = FontVariation.new(); police.base_font = ThemeDB.fallback_font; police.variation_embolden = 0.75; police.spacing_glyph = 1
	for n in TERRES: if ResourceLoader.exists("res://images/carte_%s.png" % n): cartes[n] = load("res://images/carte_%s.png" % n)
	for id in Empreintes.TOUT: _icone(id)
	_figer()
func _figer() -> void: # une fois les photos prises, on garde les images et on rend la memoire des trente-deux petits decors
	if DisplayServer.get_name() == "headless": return
	for i in 3: await RenderingServer.frame_post_draw
	for id in Empreintes.TOUT:
		var v: SubViewport = photos[id]; var im := v.get_texture().get_image(); if im == null or im.is_empty(): continue
		icones[id] = ImageTexture.create_from_image(im); photos.erase(id); v.queue_free(); queue_redraw(); await RenderingServer.frame_post_draw
var photos := {}
func _icone(id: String) -> void: # photo du modele, prise une seule fois
	var v := SubViewport.new(); v.size = Vector2i(192, 192); v.transparent_bg = true; v.own_world_3d = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(v)
	var o := Modele.creer(id, 0.0, 0.03); v.add_child(o); Modele.param(o, "vif", 1.0); o.rotation.y = 0.55 if id != "rondin" else 1.0; if id == "filant": o.rotation.x = 0.5
	var b := AABB(); var un := true
	for m in Modele.maillages(o).filter(func(q: MeshInstance3D) -> bool: return q.visible): var a: AABB = o.transform * m.transform * m.get_aabb(); b = a if un else b.merge(a); un = false
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = b.size.length() * 0.80; v.add_child(c); c.position = b.get_center() + Vector3(0, 3.0, 6.0); c.look_at_from_position(c.position, b.get_center())
	if id == "bulle": for m in Modele.maillages(o): var f := StandardMaterial3D.new(); f.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; f.albedo_color = Color("#8fe3f2"); var g := StandardMaterial3D.new(); g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; g.albedo_color = ENCRE; g.cull_mode = BaseMaterial3D.CULL_FRONT; g.grow = true; g.grow_amount = 0.06; f.next_pass = g; m.material_override = f   # transparente, elle ne se verrait pas sur la carte
	if id == "bulle": for q in [[Vector3(-0.42, 0.50, 0.95), 0.20], [Vector3(-0.12, 0.72, 0.95), 0.09]]: var r := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = q[1]; s.height = q[1] * 2.0; r.mesh = s; var f := StandardMaterial3D.new(); f.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; f.no_depth_test = true; f.render_priority = 1; f.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; r.material_override = f; v.add_child(r); r.position = b.get_center() + q[0]
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-40, 30, 0); l.light_energy = 0.9; v.add_child(l); var w := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#b0a4f0"); e.ambient_light_energy = 0.7; w.environment = e; v.add_child(w); icones[id] = v.get_texture(); photos[id] = v

func _process(dt: float) -> void:
	size = get_viewport_rect().size; t += dt; avis_t = maxf(0, avis_t - dt); g_t = maxf(0, g_t - dt)
	if not lignes.is_empty(): 
		var av := int(lettre); lettre += dt * 48.0
		if int(lettre) / 5 != av / 5 and lettre < str(lignes[0]).length(): Sons.jouer("mot", jeu.oreille(), 0.5)
	if not vr or Etat.finesse == 2: queue_redraw(); return
	# casque seul : on redessine quand quelque chose change, sinon une image sur cinq (la boussole, les lettres qui defilent)
	var k := [ecran, sel, size, lignes.size(), Etat.vie, Etat.ocre_max, Etat.vie_max, Etat.ambres, Etat.courant(), avis, g1, avis_t > 0.0, g_t > 0.0, voile > 0.0]; attente -= 1
	var page := get_viewport() as SubViewport
	if attente <= 0 or k != cle: cle = k; attente = 5; queue_redraw(); page.render_target_update_mode = SubViewport.UPDATE_ALWAYS if jeu.vr and jeu.vr.couche else SubViewport.UPDATE_ONCE
	elif jeu.vr and jeu.vr.couche: page.render_target_update_mode = SubViewport.UPDATE_DISABLED   # le casque garde la derniere page ; UPDATE_ONCE lui ferait refaire son image a chaque fois
var cle: Array = []; var attente := 0
func toast(s: String) -> void: avis = s; avis_t = 4.5
func gain(a: String, b: String) -> void: g1 = a; g2 = b; g_t = 4.0; g_d = 5.0; g_id = ""; jeu.heros.visage.joie()
func carte_liane() -> void: g1 = "La liane d'Ougo"; g2 = jeu.touche("liane") + " accrocher une chose et la tirer      " + jeu.touche("inverse") + " se laisser emmener par elle"; g_t = 9.0; g_d = 9.0; g_id = "liane"; Sons.jouer("gagne", jeu.oreille(), 0.6)
func carte_empreinte(id: String) -> void: g1 = "Empreinte apprise : " + Empreintes.TOUT[id].nom; g2 = Empreintes.TOUT[id].aide; g_t = 5.0; g_d = 5.0; g_id = id; jeu.heros.visage.joie()
func parler(n: String, l: Array, f := Callable()) -> void: qui = n; lignes = l.duplicate(); lettre = 0.0; apres = f; jeu.heros.bloque = true
func suite() -> void:
	if lignes.is_empty(): return
	if lettre < str(lignes[0]).length(): lettre = 9999.0; return
	lignes.pop_front(); lettre = 0.0
	if lignes.is_empty(): jeu.heros.bloque = false; if apres.is_valid(): apres.call()

# ------------------------------------------------------------ outils de dessin
static var disque: Texture2D
func rond(c: Vector2, r: float, k: Color) -> void: # un rond lisse, tire d'une image toute prete : en tracer un vrai a chaque image coutait plus cher au processeur que le reste du jeu
	if disque == null:
		var im := Image.create(128, 128, false, Image.FORMAT_RGBA8)
		for y in 128:
			for x in 128: im.set_pixel(x, y, Color(1, 1, 1, clampf(62.5 - Vector2(x - 63.5, y - 63.5).length(), 0.0, 1.0)))
		im.generate_mipmaps(); disque = ImageTexture.create_from_image(im)
	var g := r * 64.0 / 62.0; draw_texture_rect(disque, Rect2(c - Vector2(g, g), Vector2(g, g) * 2.0), false, k)
func txt(p: Vector2, s: String, n: int, c := ENCRE, al := HORIZONTAL_ALIGNMENT_LEFT, l := -1.0, bord := 0, cb := PEAU) -> void:
	if al == HORIZONTAL_ALIGNMENT_CENTER and l < 0: l = 1560.0; p.x -= 780.0
	if bord > 0: draw_string_outline(police, p, s, al, l, n, bord, cb)
	draw_string(police, p, s, al, l, n, c)
func peau(r: Rect2, c := PEAU, g := 1.0, bord := ENCRE) -> void: # morceau de peau tendue, bords irreguliers
	var pts := PackedVector2Array(); var n := 36; var ce := r.get_center(); var h := r.size / 2
	for i in n:
		var a := i * TAU / n; var q := Vector2(signf(cos(a)) * pow(absf(cos(a)), minf(0.38, 0.38 * h.y / h.x * 1.6)), signf(sin(a)) * pow(absf(sin(a)), minf(0.38, 0.38 * h.x / h.y)))
		pts.append(ce + q * h + q.normalized() * (sin(a * 5 + r.size.x) * 2.2 + sin(a * 11 + r.size.y) * 1.5) * g)
	var om := PackedVector2Array(); for p in pts: om.append(p + Vector2(4, 7))
	draw_colored_polygon(om, Color(0.1, 0.02, 0.08, 0.28)); draw_colored_polygon(pts, c); pts.append(pts[0]); draw_polyline(pts, bord, 4.5, true)
func main_dessin(p: Vector2, s: float, c: Color) -> void:
	for a in [[-2.75, 0.62], [-2.15, 0.86], [-1.65, 0.95], [-1.15, 0.88], [-0.45, 0.66]]: draw_line(p, p + Vector2(cos(a[0]), sin(a[0])) * s * a[1], c, s * 0.24, true); rond(p + Vector2(cos(a[0]), sin(a[0])) * s * a[1], s * 0.12, c)
	rond(p + Vector2(0, s * 0.05), s * 0.42, c)
func but_dessin(f: String, p: Vector2, c: Color, e: float) -> void:
	if f == "main": main_dessin(p, 25 * e, ENCRE); main_dessin(p, 19 * e, c); return
	if f == "fleur": # Grande Fleur
		for z in [[1.0, ENCRE], [0.76, c]]:
			for i in 7: var a := i * TAU / 7 - PI / 2; rond(p + Vector2(cos(a), sin(a)) * 14 * e, 11.5 * e * z[0], z[1])
		rond(p, 9 * e, ENCRE); rond(p, 6.5 * e, JAUNE); return
	if f == "patte": # Patte de Ronron : un coussinet et quatre doigts
		for z in [[2.6, ENCRE], [0.0, c]]:
			rond(p + Vector2(0, 7) * e, (10.0 + z[0]) * e, z[1]); rond(p + Vector2(-6.5, 10) * e, (6.0 + z[0]) * e, z[1]); rond(p + Vector2(6.5, 10) * e, (6.0 + z[0]) * e, z[1])
			for q in [[-15.0, -3.0], [-6.0, -13.0], [6.0, -13.0], [15.0, -3.0]]: rond(p + Vector2(q[0], q[1]) * e, (4.8 + z[0]) * e, z[1])
		return
	if f == "plume": # un Grand Vent : une plume
		for z in [[1.0, ENCRE], [0.70, c]]:
			var pts := PackedVector2Array(); for i in 17: var u := i / 16.0; var a := Vector2(-13 + 26 * u, 15 - 30 * u); pts.append(p + (a + Vector2(-0.75, -0.66) * sin(u * PI) * 11.0 * z[0]) * e)
			for i in 17: var u := 1.0 - i / 16.0; var a := Vector2(-13 + 26 * u, 15 - 30 * u); pts.append(p + (a + Vector2(0.75, 0.66) * (sin(u * PI) * 11.0 * z[0] + 0.05)) * e)
			draw_colored_polygon(pts, z[1])
		draw_line(p + Vector2(-17, 20) * e, p + Vector2(7, -8) * e, ENCRE, 2.4 * e, true); return
	if f == "perle": # une perle dans sa coquille ouverte
		for z in [[1.0, ENCRE], [0.74, Color("#fff0d8")]]: for i in 5: var a := PI * (1.1 + 0.2 * i); rond(p + Vector2(cos(a) * 13.0, sin(a) * 12.0 + 3.0) * e, 7.0 * e * z[0], z[1])
		rond(p + Vector2(0, 4) * e, 11.5 * e, ENCRE); rond(p + Vector2(0, 4) * e, 9.0 * e, c); rond(p + Vector2(-3, 1) * e, 2.6 * e, Color.WHITE); return
	if f == "caillou": # un caillou de Geant, qui dort
		for z in [[1.0, ENCRE], [0.80, c]]: rond(p + Vector2(-6, 3) * e, 13.5 * e * z[0], z[1]); rond(p + Vector2(6, 1) * e, 14.5 * e * z[0], z[1])
		for x: float in [-6.0, 6.0]: draw_arc(p + Vector2(x, 0) * e, 3.6 * e, 0.3, PI - 0.3, 8, ENCRE, 2.2 * e, true)
		return
	if f == "tache": # une tache de couleur
		for z in [[1.0, ENCRE], [0.80, c]]: for q: Array in [[0, 0, 13], [-11, 6, 6], [10, 8, 7], [8, -10, 5]]: rond(p + Vector2(q[0], q[1]) * e, q[2] * e * z[0], z[1])
		return
	if f == "porteur": # un vieux menhir, les yeux fermes
		for z in [[1.0, ENCRE], [0.80, c]]: rond(p + Vector2(0, -7) * e, 11.5 * e * z[0], z[1]); rond(p + Vector2(0, 8) * e, 10.5 * e * z[0], z[1])
		for x: float in [-4.5, 4.5]: draw_arc(p + Vector2(x, -8) * e, 3.0 * e, 0.3, PI - 0.3, 8, ENCRE, 2.0 * e, true)
		return
	if f == "voix": # Grande Voix : une conque
		for z in [[2.8, ENCRE], [0.0, c]]:
			rond(p + Vector2(4, 3) * e, (12.5 + z[0]) * e, z[1]); rond(p + Vector2(-8, -5) * e, (7.5 + z[0]) * e, z[1]); rond(p + Vector2(-14.5, -12) * e, (4.0 + z[0]) * e, z[1])
		draw_arc(p + Vector2(5, 3) * e, 6.5 * e, 0.4, 5.4, 18, ENCRE, 2.6 * e, true); return
	if f == "cristal": # Cristal d'aurore
		for z in [[1.0, ENCRE], [0.74, c]]:
			for q in [[-0.42, 0.70, 7.0], [0.42, 0.72, 7.0], [0.0, 1.0, 9.5]]: var a := Vector2(sin(q[0]), -cos(q[0])); var b := Vector2(-a.y, a.x); var o := p + Vector2(0, 17) * e; var l: float = 40.0 * q[1] * e; var r: float = q[2] * e * z[0]; draw_colored_polygon(PackedVector2Array([o + b * r * 0.7 + a * 2.0, o + b * r + a * l * 0.65, o + a * (l - (1.0 - z[0]) * 14.0 * e), o - b * r + a * l * 0.65, o - b * r * 0.7 + a * 2.0]), z[1])
		return
	draw_line(p + Vector2(0, 2) * e, p + Vector2(0, 17) * e, ENCRE, 15 * e, true); draw_line(p + Vector2(0, 2) * e, p + Vector2(0, 15) * e, Color("#fff0dc"), 8 * e, true) # champilampe
	for k in [[25.0, ENCRE], [20.0, c]]:
		var pts := PackedVector2Array(); for i in 17: var a := PI + i * PI / 16; pts.append(p + Vector2(cos(a) * k[0], sin(a) * k[0] * 0.92 + (5.0 if k[0] > 22 else 2.0)) * e)
		draw_colored_polygon(pts, k[1])
	for q in [Vector2(-9, -6), Vector2(3, -10), Vector2(10, -3)]: rond(p + q * e, 3.0 * e, Color(1, 1, 0.9))
func liane_dessin(p: Vector2, s: float, vive := true) -> void: # une liane enroulee, avec son bout qui depasse
	var pts := PackedVector2Array(); for i in 49: var a := i * 0.27; pts.append(p + Vector2(cos(a), sin(a)) * s * (0.16 + 0.62 * i / 48.0))
	pts.append(pts[-1] + Vector2(-s * 0.02, s * 0.20)); pts.append(pts[-1] + Vector2(s * 0.10, s * 0.16)); pts.append(pts[-1] + Vector2(s * 0.20, s * 0.04))
	for q in [[0.34, ENCRE], [0.19, Color("#4fd68a") if vive else Color("#8fb8a0")]]: draw_polyline(pts, q[1], s * q[0], true); rond(pts[0], s * q[0] / 2, q[1]); rond(pts[-1], s * q[0] / 2, q[1])
func flamme(p: Vector2, s: float, plein: bool) -> void:
	var f := sin(t * 7.0 + p.x) * 0.06 if plein else 0.0
	for k in [[1.0, OCRE if plein else Color("#7d6a78")], [0.6, JAUNE if plein else Color("#9a8894")]]:
		var pts := PackedVector2Array(); var z: float = s * k[0]
		for i in 20: var a := i * TAU / 20; var y := -cos(a); var x := sin(a) * (0.62 if y > 0 else 0.62 * (1.0 + y * 0.95)); pts.append(p + Vector2(x * z + (f * s if y < -0.5 else 0.0), y * z * (1.0 if y > 0 else 1.35) * (0.62 if y > 0 else 1.0) + s * 0.25 * (1 - k[0])))
		draw_colored_polygon(pts, k[1]); if k[0] == 1.0: pts.append(pts[0]); draw_polyline(pts, ENCRE, 3.5, true)
func pot(p: Vector2, plein: bool) -> void:
	rond(p, 15, ENCRE); rond(p, 11.5, OCRE if plein else Color("#a08a86")); if plein: rond(p + Vector2(-3.5, -4), 3.2, Color("#ffd9a8"))

func _draw() -> void:
	var S := size; zones.clear()
	if jeu == null: return
	if ecran == "titre": _titre(S)
	elif jeu.heros and jeu.joue and ecran not in ["carte", "fin"]: _jeu(S)
	if ecran == "menu" or ecran == "titre": _menu(S)
	elif ecran == "roue": _roue(S)
	elif ecran == "carte": _carte(S)
	elif ecran == "fin": _fin(S)
	if voile > 0.0 and not vr: draw_rect(Rect2(Vector2.ZERO, S), Color(0.97, 0.93, 0.95, voile))

func _jeu(S: Vector2) -> void:
	var h: Heros = jeu.heros
	# vie et ocre
	var serre := minf(44.0, 360.0 / Etat.vie_max)
	for i in Etat.vie_max: flamme(Vector2(56 + i * serre, 62), 21, i < Etat.vie)
	var pris := h.cout_total()
	for i in Etat.ocre_max: pot(Vector2(54 + i * 36, 112), i < Etat.ocre_max - pris)
	# mains et ambre
	var x := S.x - 60
	rond(Vector2(x, 56), 17, ENCRE); rond(Vector2(x, 56), 13, JAUNE); rond(Vector2(x - 4, 51), 4, Color.WHITE); txt(Vector2(x - 130, 68), str(Etat.ambres), 32, ENCRE, HORIZONTAL_ALIGNMENT_RIGHT, 100, 9)
	var i2 := 0
	for b in jeu.monde.d.get("buts", [["main_rouge", "main", "#ff4b2b"], ["main_jaune", "main", "#ffc928"], ["main_bleue", "main", "#2fb4ff"]]): but_dessin(b[1], Vector2(x - 190 - i2 * 50, 60), Color(b[2]) if Etat.fait(b[0]) else Color("#cfc3cf"), 1.0); i2 += 1
	if ecran != "" : return
	_boussole(Vector2(S.x - 84, 156))
	# empreinte choisie
	var id := Etat.courant(); var b := Vector2(S.x / 2, S.y - 92)
	if id != "" and not degage:   # en pleine course, rien ne cache la piste
		for k in [1, -1]:
			var o := Etat.voisine(k); if o == id or (k == -1 and o == Etat.voisine(1)): continue
			var r := Rect2(b + Vector2(k * 112 - 36, -26), Vector2(72, 72)); peau(r, Color("#f0cfa0")); draw_texture_rect(icones[o], r.grow(-3), false, Color(1, 1, 1, 0.75))
		var r2 := Rect2(b - Vector2(62, 66), Vector2(124, 124)); peau(r2, PEAU, 1.4); draw_texture_rect(icones[id], r2.grow(-5), false)
		for k in Empreintes.TOUT[id].cout: pot(b + Vector2(-46 + k * 26, 48), true)
		txt(Vector2(S.x / 2, S.y - 12), Empreintes.TOUT[id].nom, 22, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, -1, 8)
	if Etat.fait("su_liane") and not degage: # la liane est toujours la : son dessin et sa touche le rappellent, et brillent quand elle peut accrocher quelque chose
		var prise := h.lie != null or h.cible_liane != null; var c := b + Vector2(232, 10); peau(Rect2(c - Vector2(36, 36), Vector2(72, 72)), Color("#fff3dc") if prise else Color("#f0cfa0")); liane_dessin(c + Vector2(-2, 3), 27.0 * (1.0 + (sin(t * 6.0) * 0.07 if prise else 0.0)), prise)
		txt(Vector2(c.x, S.y - 12), jeu.touche("liane") + " Liane", 20, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, -1, 8)
	if lignes.is_empty():
		var ty := S.y - 192; var inv := ""
		if h.proche and is_instance_valid(h.proche): inv = jeu.touche("agir") + "  " + h.proche.invite()
		elif h.monture == null and h.a_crever(): inv = jeu.touche("agir") + "  Crever la bulle"
		elif h.monture is ObjetDesert: inv = jeu.touche("agir") + "  Sortir de la coquille"
		elif h.monture: inv = jeu.touche("saut") + ("  Sauter du scarabée" if h.monture.ecorce else "  Sauter du nautile" if h.monture.id == "nautile" else "  Sauter du traîneau      Recule pour freiner")
		elif h.canne: inv = ("Stick gauche" if jeu.vr or jeu.manette else "Flèches") + "  Guider la tortue      " + jeu.touche("saut") + "  Descendre      " + jeu.touche("liane") + "  Lâcher"
		elif h.lie: inv = jeu.touche("inverse") + ("  Redevenir le guide      " if h.inverse else "  Se laisser emmener      ") + jeu.touche("liane") + "  Lâcher"
		elif h.plane: inv = "Saute de haut en tenant " + jeu.touche("saut") + " pour planer      " + jeu.touche("peindre") + "  Lâcher"
		elif h.appel(): inv = jeu.touche("liane") + "  Lancer la liane" + (" à la libellule" if h.cible_liane is Mecanisme else ""); _fleche(S, h.cible_liane.global_position)
		if inv != "" and not degage: var w := police.get_string_size(inv, 0, -1, 25).x; peau(Rect2(S.x / 2 - w / 2 - 28, ty - 34, w + 56, 52), Color("#fff3dc")); txt(Vector2(S.x / 2, ty + 1), inv, 25, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)
	else: _dialogue(S)
	if chrono > 0.0: var r := Rect2(S.x / 2 - 70, 170, 140, 74); peau(r, JAUNE if chrono > 8.0 else Color("#ff8a6a"), 1.4); txt(Vector2(S.x / 2, 222), str(ceili(chrono)), 44, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)
	elif compte != "": var r := Rect2(40, 142, 210, 70); peau(r, JAUNE, 1.4); txt(Vector2(145, 191), compte, 42, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)
	if g_t > 0.0:
		var a := minf(1.0, minf(g_t, (g_d - g_t) * 5.0 + 0.2)); var w := maxf(police.get_string_size(g1, 0, -1, 36).x, police.get_string_size(g2, 0, -1, 23).x) + (150 if g_id != "" else 0); var r := Rect2(S.x / 2 - w / 2 - 44, 108 - (1 - a) * 40, w + 88, 124); peau(r, PEAU, 1.6)
		var dx := 0.0
		if g_id == "liane": liane_dessin(r.position + Vector2(76, 58), 42.0); dx = 60.0
		elif g_id != "": draw_texture_rect(icones[g_id], Rect2(r.position + Vector2(18, 4), Vector2(116, 116)), false); dx = 60.0
		txt(Vector2(S.x / 2 + dx, r.position.y + 54), g1, 36, OCRE, HORIZONTAL_ALIGNMENT_CENTER); txt(Vector2(S.x / 2 + dx, r.position.y + 94), g2, 23, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)
	elif avis_t > 0.0: var w := police.get_string_size(avis, 0, -1, 24).x; peau(Rect2(S.x / 2 - w / 2 - 30, 100, w + 60, 56), Color("#fff3dc")); txt(Vector2(S.x / 2, 137), avis, 24, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)
	elif jeu.objectif() != "" and lignes.is_empty(): _objectif(S)
func _objectif(S: Vector2) -> void: # entre les flammes et les cristaux ; trop long, il passe sur deux lignes
	var o: String = jeu.objectif(); var place := 2.0 * minf(S.x / 2 - 90 - (Etat.vie_max - 1) * minf(44.0, 360.0 / Etat.vie_max), 420.0)
	if police.get_string_size(o, 0, -1, 23).x <= place: txt(Vector2(S.x / 2, 66), o, 23, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, -1, 9); return
	var m := o.length() / 2; var k := 0
	for i in o.length(): if o[i] == " " and absi(i - m) < absi(k - m): k = i
	txt(Vector2(S.x / 2, 52), o.left(k), 23, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, -1, 9); txt(Vector2(S.x / 2, 82), o.substr(k + 1), 23, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, -1, 9)
func cap_vers(d: Vector2) -> float: # angle d'une direction du monde (x vers l'est, y vers le sud) par rapport a la vue : 0 devant, positif a droite
	var c: Camera3D = jeu.vr.cam if jeu.vr else jeu.cam; var f := -c.global_basis.z; return wrapf(atan2(d.x, -d.y) - atan2(f.x, -f.z), -PI, PI)
func buts_restants() -> Array: return jeu.monde.d.get("carte", {}).get("buts", []).filter(func(l: Array) -> bool: return not Etat.fait(l[0]))
func _boussole(p: Vector2) -> void: # le nord en rouge ; au bord, une pastille de couleur vers chaque but de la carte qui reste a trouver
	rond(p + Vector2(3, 6), 50, Color(0.1, 0.02, 0.08, 0.28)); rond(p, 50, ENCRE); rond(p, 45.5, Color("#fff3dc"))
	var n := cap_vers(Vector2(0, -1)); var h: Vector3 = jeu.heros.global_position
	for i in 8: var a := n + i * PI / 4; var v := Vector2(sin(a), -cos(a)); if i % 2 == 1: draw_line(p + v * 36, p + v * 42, Color("#b9a08a"), 3.0, true)
	var u := Vector2(sin(n), -cos(n)); var w := Vector2(-u.y, u.x) * 7.5
	draw_colored_polygon(PackedVector2Array([p - w, p + u * 22, p + w]), OCRE); draw_colored_polygon(PackedVector2Array([p - w, p - u * 22, p + w]), Color("#b9a08a")); rond(p, 4.5, ENCRE)
	for q in [["N", 0.0], ["E", PI / 2], ["S", PI], ["O", -PI / 2]]: var a: float = n + q[1]; txt(p + Vector2(sin(a), -cos(a)) * 33 + Vector2(-20, 7), q[0], 21 if q[0] == "N" else 17, OCRE if q[0] == "N" else ENCRE, HORIZONTAL_ALIGNMENT_CENTER, 40)
	for l in buts_restants():
		var d: Vector2 = l[1] - Vector2(h.x, h.z); if d.length() < 5.0: continue
		var a := cap_vers(d); var v := p + Vector2(sin(a), -cos(a)) * 50; rond(v, 10.5, ENCRE); rond(v, 7.5, Color(l[2]))
func _fleche(S: Vector2, p: Vector3) -> void: # la cible est hors de l'ecran : une fleche verte au bord dit ou regarder
	if vr or jeu.cam == null: return
	var z := Rect2(110, 170, S.x - 220, S.y - 440); var l: Vector3 = jeu.cam.global_transform.affine_inverse() * p; var v: Vector2 = jeu.cam.unproject_position(p)
	if l.z < 0.0 and v.x > 20.0 and v.y > 20.0 and v.x < S.x - 20.0 and v.y < S.y - 20.0: return
	var d := Vector2(l.x, -l.y).normalized() if l.z >= 0.0 else (v - z.get_center()).normalized()
	if d == Vector2.ZERO: d = Vector2.DOWN
	var c := z.get_center() + d * minf(z.size.x / 2 / maxf(absf(d.x), 0.001), z.size.y / 2 / maxf(absf(d.y), 0.001)) + d * sin(t * 6.0) * 7.0; var n := Vector2(-d.y, d.x)
	for q in [[8.0, ENCRE], [0.0, Color("#7dffb0")]]: draw_colored_polygon(PackedVector2Array([c + d * (44 + q[0] * 1.5), c + n * (32 + q[0] * 1.4) - d * (8 + q[0]), c + n * 13 - d * 8 + n * q[0] - d * q[0], c + n * (13 + q[0]) - d * (34 + q[0]), c - n * (13 + q[0]) - d * (34 + q[0]), c - n * (13 + q[0]) - d * (8 + q[0]), c - n * (32 + q[0] * 1.4) - d * (8 + q[0])]), q[1])
func _dialogue(S: Vector2) -> void:
	var r := Rect2(S.x / 2 - 520, S.y - 262, 1040, 196); peau(r, Color("#fff3dc"), 2.0); var w := police.get_string_size(qui, 0, -1, 27).x; peau(Rect2(r.position + Vector2(36, -30), Vector2(w + 48, 52)), JAUNE); txt(r.position + Vector2(60, 5), qui, 27)
	draw_multiline_string(police, r.position + Vector2(52, 72), str(lignes[0]).left(int(lettre)), HORIZONTAL_ALIGNMENT_LEFT, 930, 30, 4, ENCRE)
	if lettre >= str(lignes[0]).length(): main_dessin(r.end - Vector2(54, 40 + sin(t * 6) * 5), 20, OCRE)
func _titre(S: Vector2) -> void: # OUGO, trace a la main
	var c := Vector2(S.x * 0.5, S.y * 0.27); var e := 1.0
	for q in [[34.0, ENCRE], [22.0, Color("#fff3dc")]]:
		var l: float = q[0]; var k: Color = q[1]
		for x in [-300.0, 306.0]:
			var p := PackedVector2Array()
			for i in 33: var a := i * TAU / 32; p.append(c + Vector2(x + cos(a) * 68, sin(a) * 78 + sin(x) * 6))
			draw_polyline(p, k, l, true)
		var u := PackedVector2Array([c + Vector2(-172, -78)]); for i in 17: var a := PI - i * PI / 16; u.append(c + Vector2(-112 + cos(a) * 58, 24 + sin(a) * 56)); 
		u.append(c + Vector2(-54, -80)); draw_polyline(u, k, l, true); rond(u[0], l / 2, k); rond(u[-1], l / 2, k)
		var g := PackedVector2Array(); for i in 27: var a := -0.75 - i * 0.205; g.append(c + Vector2(98 + cos(a) * 68, sin(a) * 78)); 
		g.append(c + Vector2(112, 14)); draw_polyline(g, k, l, true); rond(g[0], l / 2, k); rond(g[-1], l / 2, k)
	main_dessin(c + Vector2(306, 14), 46, ENCRE); main_dessin(c + Vector2(306, 14), 37, OCRE); e = 1.0
	txt(c + Vector2(0, 158), "La Main d'Ocre", 54, OCRE, HORIZONTAL_ALIGNMENT_CENTER, -1, 16, Color("#fff3dc"))
func ouvrir_menu(titre: String, l: Array, genre := "menu") -> void: menu = {"titre": titre, "l": l}; sel = 0; ecran = genre
func _menu(S: Vector2) -> void:
	var l: Array = menu.l; var n := l.size(); var pas := minf(66.0, (S.y * 0.46 if ecran == "titre" else S.y - 190.0) / maxi(n, 1)); var y := S.y * (0.53 if ecran == "titre" else 0.5) - (0.0 if ecran == "titre" else n * pas / 2.0)
	if ecran == "menu": draw_rect(Rect2(Vector2.ZERO, S), Color(0.16, 0.05, 0.14, 0.45)); txt(Vector2(S.x / 2, y - 46), menu.titre, 46, Color("#fff3dc"), HORIZONTAL_ALIGNMENT_CENTER, -1, 14, ENCRE)
	for i in n:
		var s: String = l[i][0].call() if l[i][0] is Callable else l[i][0]; var w := maxf(330.0, police.get_string_size(s, 0, -1, 29).x + 70); var r := Rect2(S.x / 2 - w / 2, y + i * pas, w, pas - 12); zones.append(r)
		peau(r, JAUNE if i == sel else PEAU, 1.0); txt(Vector2(S.x / 2, y + i * pas + pas / 2 + 4), s, 29, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)
		if i == sel: main_dessin(Vector2(r.position.x - 34 + sin(t * 5) * 4, r.get_center().y + 4), 23, ENCRE); main_dessin(Vector2(r.position.x - 34 + sin(t * 5) * 4, r.get_center().y + 4), 17, OCRE)
var rangs: Array = []   # les lignes de la page des empreintes ; peu d'empreintes : une grille, sinon une ligne par famille
func _ranger() -> void:
	rangs = []
	if Etat.connus.size() <= 8:
		for i in range(0, Etat.connus.size(), 4): rangs.append(["", Etat.connus.slice(i, i + 4)])
		return
	for f in Empreintes.FAMILLES:
		var l: Array = f[1].filter(func(q: String) -> bool: return Etat.connus.has(q))
		if not l.is_empty(): rangs.append([f[0], l])
func ordre() -> Array:
	var l := []; for q in rangs: l.append_array(q[1])
	return l
func ouvrir_roue() -> void: _ranger(); ecran = "roue"; sel = maxi(ordre().find(Etat.courant()), 0)
func favori() -> void: # met l'empreinte regardee parmi les favorites, ou l'enleve
	var l := ordre(); if ecran == "roue" and sel < l.size(): Sons.jouer("dalle" if Etat.favori(l[sel]) else "mot", jeu.oreille(), 0.6)
func _roue(S: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, S), Color(0.16, 0.05, 0.14, 0.55)); _ranger(); var li := rangs.size(); var large: int = rangs.reduce(func(m: int, q: Array) -> int: return maxi(m, q[1].size()), 0); var familles: bool = li > 0 and rangs[0][0] != ""
	var w := minf(180.0, 600.0 / maxi(li, 1)) if not familles else minf(140.0, 600.0 / li); var o := Vector2(S.x / 2 - large * w / 2 + (130.0 if familles else 0.0), S.y / 2 - li * w / 2 - 40); var i := 0
	txt(Vector2(S.x / 2, o.y - 26), "Les empreintes d'Ougo", 42, Color("#fff3dc"), HORIZONTAL_ALIGNMENT_CENTER, -1, 14, ENCRE)
	for y in li:
		if familles: txt(Vector2(o.x - 420, o.y + (y + 0.5) * w + 9), rangs[y][0], 27, Color("#fff3dc"), HORIZONTAL_ALIGNMENT_RIGHT, 400, 10, ENCRE)
		for x in rangs[y][1].size():
			var id: String = rangs[y][1][x]; var r := Rect2(o + Vector2(x, y) * w + Vector2(7, 7), Vector2(w - 14, w - 14)); zones.append(r); peau(r, JAUNE if i == sel else PEAU, 1.4); draw_texture_rect(icones[id], r.grow(-8), false); i += 1
			for k in Empreintes.TOUT[id].cout: pot(r.position + Vector2(20 + k * 25, r.size.y - 16), true)
			if Etat.favoris.has(id): main_dessin(r.position + Vector2(r.size.x - 18, 20), 21, ENCRE); main_dessin(r.position + Vector2(r.size.x - 18, 20), 15, OCRE)
	var l := ordre(); if l.is_empty(): return
	var q: Dictionary = Empreintes.TOUT[l[clampi(sel, 0, l.size() - 1)]]; var y := o.y + li * w + 14; var lp := maxf(800.0, police.get_string_size(q.aide, 0, -1, 23).x + 70.0); peau(Rect2(S.x / 2 - lp / 2, y, lp, 90), PEAU); txt(Vector2(S.x / 2, y + 38), q.nom, 31, OCRE, HORIZONTAL_ALIGNMENT_CENTER); txt(Vector2(S.x / 2, y + 72), q.aide, 23, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)
	txt(Vector2(S.x / 2, y + 122), jeu.touche("favori") + (" ajouter aux favorites" if not Etat.favoris.has(l[clampi(sel, 0, l.size() - 1)]) else " enlever des favorites") + ("" if Etat.favoris.is_empty() else "      " + jeu.touche("changer") + " ne passe que par elles"), 23, Color("#fff3dc"), HORIZONTAL_ALIGNMENT_CENTER, -1, 10, ENCRE)
func _carte(S: Vector2) -> void:
	var r := Rect2(S / 2 - Vector2(700, 380), Vector2(1400, 760)); peau(r, Color("#f7dcb0"), 3.0); var q := Rect2(r.position + Vector2(50, 90), Vector2(610, 610)); txt(q.position + Vector2(40, -26), jeu.monde.d.nom, 32, OCRE)
	var dc: Dictionary = jeu.monde.d.get("carte", {})
	if cartes.has(jeu.monde.nom):
		draw_texture_rect(cartes[jeu.monde.nom], q, false); draw_rect(q, ENCRE, false, 4.0); txt(Vector2(q.get_center().x, q.position.y + 30), "N", 28, OCRE, HORIZONTAL_ALIGNMENT_CENTER, -1, 9); var f := func(p: Vector2) -> Vector2: return q.position + (p / 160.0 + Vector2(0.5, 0.5)) * q.size
		for l in dc.mots: txt(f.call(l[0]) + Vector2(0, 26), l[1], 17, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, -1, 6)
		for l in dc.buts: but_dessin("tache" if l[0].begins_with("co_") else "caillou" if l[0].begins_with("pg_caillou") else "perle" if l[1] == "perle" and dc.get("lagon", false) else "main" if l[0].begins_with("main_") else ("fleur" if l[0].begins_with("fleur_") else ("cristal" if l[0].begins_with("cristal_") else ("patte" if l[0].begins_with("patte_") else ("voix" if l[0].begins_with("voix_") else ("plume" if l[0].begins_with("fa_vent_") else "lampe"))))), f.call(l[1]), Color(l[2]) if Etat.fait(l[0]) else Color("#d8ccd8"), 0.76)
		var p: Vector2 = f.call(Vector2(jeu.heros.global_position.x, jeu.heros.global_position.z)); rond(p, 12 + sin(t * 6) * 2, ENCRE); rond(p, 8, OCRE)
	elif jeu.monde.nom == "glissade": # la piste, tracee a la main
		draw_rect(q, Color("#dfe6fb")); draw_rect(q, ENCRE, false, 4.0); txt(Vector2(q.get_center().x, q.position.y + 30), "N", 28, OCRE, HORIZONTAL_ALIGNMENT_CENTER, -1, 9); var f := func(x: float, z: float) -> Vector2: return q.position + (Vector2(x, z) / 240.0 + Vector2(0.5, 0.5)) * q.size
		var l := PackedVector2Array(); for c: Vector2 in jeu.monde.region.fil: l.append(f.call(c.x, c.y))
		draw_polyline(l, ENCRE, 20.0, true); draw_polyline(l, Color("#9fd4ff"), 13.0, true); txt(l[0] + Vector2(0, -22), "Départ", 20, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, -1, 6); txt(l[-1] + Vector2(0, 40), "Arrivée", 20, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, -1, 6)
		var p: Vector2 = f.call(jeu.heros.global_position.x, jeu.heros.global_position.z); rond(p, 12 + sin(t * 6) * 2, ENCRE); rond(p, 8, OCRE)
	else: txt(q.get_center(), "Sous la terre, pas de carte.", 24, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)
	var m := Rect2(r.position + Vector2(710, 90), Vector2(640, 610)); txt(m.position + Vector2(0, -26), "Le monde d'Ougo", 32, OCRE)
	for i in PLAN.size():
		var vue: bool = i == 0 or (i < TERRES.size() and Etat.fait("vu_" + TERRES[i])); var z: Array = PLAN[i]; var p := m.position + Vector2(z[1], z[2]) * m.size; var pts := PackedVector2Array(); for k in 24: var a := k * TAU / 24; pts.append(p + Vector2(cos(a) * 72, sin(a) * 42) * (1 + sin(a * 3 + i) * 0.12 + sin(a * 7 + i * 2) * 0.05))
		draw_colored_polygon(pts, Color(z[3]) if vue else Color("#efe6e6")); pts.append(pts[0]); draw_polyline(pts, ENCRE, 3.0 if vue else 2.0, true); txt(p + Vector2(0, 60), z[0], 15, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, -1, 5, Color("#f7dcb0")); if not vue: txt(p + Vector2(0, 9), "effacé", 17, Color("#a795a5"), HORIZONTAL_ALIGNMENT_CENTER)
func ouvrir_fin() -> void: jeu.get_tree().paused = true; ecran = "fin"; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; t_fin = 0.0
var t_fin := 0.0
const MAINS_FIN := [["L'Auroch", "#ff6f61"], ["La Salamandre", "#5fd08a"], ["Le Grand Cerf", "#8fbf4a"], ["Le Mammouth", "#8f86e8"], ["Ronron", "#ff8a4a"], ["La Reine", "#f0b040"], ["Le Vieux Ptéro", "#ff8fa8"], ["La Baleine", "#35b8e0"], ["Les Géants", "#a07ae0"]]
func _fin(S: Vector2) -> void: # la derniere page : une main pour chaque gardien, et celle du Blanc au milieu
	t_fin += 1.0 / 60.0; var r := Rect2(S / 2 - Vector2(700, 380), Vector2(1400, 760)); peau(r, Color("#fff6e4"), 3.0); var c := r.get_center()
	txt(Vector2(c.x, r.position.y + 84), "Le monde a retrouvé ses couleurs", 46, OCRE, HORIZONTAL_ALIGNMENT_CENTER)
	for i in 9:
		var k := clampf(t_fin * 1.6 - i * 0.35, 0.0, 1.0); if k <= 0.0: continue
		var a := -PI / 2 + i * TAU / 9.0; var p := c + Vector2(cos(a) * 460, 20 + sin(a) * 205); main_dessin(p, 46 * (1.35 - 0.35 * k), Color(MAINS_FIN[i][1])); txt(p + Vector2(0, 54), MAINS_FIN[i][0], 19, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)
	var g := clampf(t_fin * 1.2 - 4.0, 0.0, 1.0); if g > 0.0: main_dessin(c + Vector2(-70, 20), 92 * (1.35 - 0.35 * g), OCRE); main_dessin(c + Vector2(82, 34), 62 * (1.35 - 0.35 * g), Color("#c9bfe6"))
	if g > 0.0: txt(c + Vector2(0, 112), "Ougo et le Blanc", 24, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)
	txt(Vector2(c.x, r.end.y - 70), "OUGO, la Main d'Ocre. Une aventure dessinée du bout des doigts.", 24, ENCRE, HORIZONTAL_ALIGNMENT_CENTER); txt(Vector2(c.x, r.end.y - 32), "Merci d'avoir joué. Il reste des œufs, des crayons et de l'ambre à trouver !", 20, OCRE, HORIZONTAL_ALIGNMENT_CENTER)
func nav(dx: int, dy: int) -> void:
	var n := zones.size()
	if n == 0: return
	if ecran != "roue": sel = posmod(sel + dy, n)
	else:
		if dx != 0: sel = clampi(sel + dx, 0, n - 1)
		if dy != 0: # la ligne d'a cote, a la meme place ou au bout
			var y := 0; var x := sel; 
			while y < rangs.size() - 1 and x >= rangs[y][1].size(): x -= rangs[y][1].size(); y += 1
			var y2 := clampi(y + dy, 0, rangs.size() - 1); 
			if y2 != y:
				sel = mini(x, rangs[y2][1].size() - 1)
				for k in y2: sel += rangs[k][1].size()
	Sons.jouer("mot", jeu.oreille(), 0.6)
func survol(p: Vector2) -> bool:
	for i in zones.size(): if zones[i].has_point(p): sel = i; return true
	return false
func valider() -> void:
	if ecran in ["menu", "titre"] and sel < menu.l.size(): Sons.jouer("dalle", jeu.oreille(), 0.5); menu.l[sel][1].call()
	elif ecran == "roue": Etat.choisi = maxi(Etat.connus.find(ordre()[clampi(sel, 0, ordre().size() - 1)]), 0); Etat.change.emit(); jeu.fermer()
	elif ecran in ["carte", "fin"]: jeu.fermer()
