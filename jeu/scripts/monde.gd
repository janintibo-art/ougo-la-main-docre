class_name Monde extends Node3D
# Construit une region entiere a partir de ses donnees, et rend service a tout ce qui y vit.
var jeu; var hud; var heros: Heros; var nom := ""; var d: Dictionary; var cuit: TerrainCuit; var eau := -0.45; var lave := false; var voiles := false; var nues := false; var lagon := false; var dome: MeshInstance3D; var sous_vue := 0.0; var goutte := Color("#9df5ee"); var terre: StaticBody3D   # lave : la nappe brule ; goutte : couleur des eclaboussures
var etats := {}; var camps := {}; var env: Environment; var soleil: DirectionalLight3D; var noir := 0.0; var blanc_r: Array = []; var boss: Node3D
var dense := false   # Quest 3 : une terre tres chargee, un peu plus legere pour tenir 72 images par seconde
var region: GDScript; var pal: Dictionary; var penombre := 0.0   # penombre : obscurite voulue par un gardien
var basse := false; var nappe: MeshInstance3D; var nappe_mat: ShaderMaterial; var flottants: Node3D   # l'eau qui monte et descend
const PETITS := ["herbe", "fleur", "nenuphar", "lueurs", "brindille", "perceneige", "herbedoree", "fleurbraise", "herbesable", "fleursable", "coquillage", "pissenlit", "herbelongue"]
const BLANCS := ["blanc_a", "blanc_b", "blanc_c"]
var amb := 0.0; var ens := 0.0
var ciel_mat: ShaderMaterial; var aurore := Vector3.ZERO; var neige: CPUParticles3D   # les rubans du ciel ; la neige qui tombe
static func donnees(n: String) -> Dictionary: return load("res://scripts/regions/%s.gd" % n).donnees()

func construire(n: String) -> void:
	nom = n; region = load("res://scripts/regions/%s.gd" % n); d = region.donnees(); eau = d.eau; lave = d.get("lave", false); voiles = d.get("voiles", false); nues = d.get("nues", false); lagon = d.get("lagon", false); if nues: goutte = Color("#ffe3ec")
	if lave: goutte = Color("#ff9a5a")
	dense = Etat.finesse == 1; if dense or (jeu and jeu.vr and jeu.vr.reel and Etat.finesse == 1): get_viewport().msaa_3d = Viewport.MSAA_2X if dense else Viewport.MSAA_4X
	cuit = load("res://mondes/%s.res" % n); pal = Palettes.TOUT[d.get("palette", "jour")]
	_ciel(); _sol(); _decor()
	var i := 0
	for o in d.objets:
		var p := Vector3(o.p.x, 0, o.p.y) if o.has("p") else Vector3.ZERO; p.y = float(o.h) + (0.0 if o.g in ["fresque"] or cuit.hauteur(p.x, p.z) > eau else 0.0) if o.has("h") else cuit.hauteur(p.x, p.z)
		match o.g:
			"fresque": p.y = 0.0
			"camp": _camp(o, p); continue
			"boulet": 
				if Etat.fait(o.id): p += Vector3(5.5, 0, 3.0); p.y = cuit.hauteur(p.x, p.z)
				var b := Objet.new(); b.m = self; b.id = "boulet"; b.copie = false; b.position = p + Vector3.UP * 1.15; add_child(b); continue
			"pont": var po := Pont.new(); po.m = self; po.copie = false; po.a = o.de; po.b = o.vers; add_child(po); continue
			"marcheur", "pierreorage": # un menhir qui marchait deja sans nous
				var mh := ObjetPlateau.new(); mh.m = self; mh.id = "marcheur" if o.g == "marcheur" else "orage"; mh.copie = false; mh.rotation.y = o.get("a", 0.0); mh.position = p + Vector3.UP * 0.2; add_child(mh); mh.set_meta("nom", o.get("id", "")); continue
			"geyser", "pierre": # deja la avant Ougo : un geyser, et la vieille pierre qu'il fait danser
				var x: Objet = ObjetVolcan.new() if o.g == "geyser" else Objet.new(); x.m = self; x.id = "geyser" if o.g == "geyser" else "bloc"; x.copie = false; x.position = p + Vector3.UP * (0.0 if o.g == "geyser" else 0.3); add_child(x); if o.g == "pierre": x.add_to_group("levables")
				continue
			"boss": boss = {"salamandre": Salamandre, "cerf": Cerf, "mammouth": Mammouth, "ronron": Ronron, "reine": Reine, "auvent": Auvent, "baleine": Baleine, "geants": Geants, "blanc": Blanc}.get(o.id, Boss).new(); boss.m = self; boss.d = o; boss.position = p; add_child(boss); continue
		if o.g == "ambre": o.id = "ambre_%s_%d" % [n, i]; i += 1
		var x: Mecanisme = MecaGlisse.new() if o.g == "glisse" else MecaForet.new() if o.g in MecaForet.GENRES else MecaPapier.new() if o.g in MecaPapier.FEUILLES else MecaPlateau.new() if o.g in MecaPlateau.PIERRES else MecaArchipel.new() if o.g in MecaArchipel.COQUES else MecaFalaises.new() if o.g in MecaFalaises.PLUMES else MecaDesert.new() if o.g in MecaDesert.SABLES else (MecaVolcan.new() if o.g in MecaVolcan.TRUCS else (MecaToundra.new() if o.g in MecaToundra.CHOSES else Mecanisme.new())); x.m = self; x.d = o; x.position = p; add_child(x)
	blanc_r = []
	for k in 3:
		var b: Array = d.get("blancs", []); var z := Vector4.ZERO
		if k < b.size(): var r: float = 0.0 if Etat.fait(b[k][2]) else b[k][1]; z = Vector4(b[k][0].x, 0, b[k][0].y, r); blanc_r.append(r)
		RenderingServer.global_shader_parameter_set(BLANCS[k], z)
	RenderingServer.global_shader_parameter_set("bord_monde", d.bord)

func _ciel() -> void:
	var we := WorldEnvironment.new(); env = Environment.new(); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/ciel.gdshader" if Etat.finesse == 2 else "res://shaders/ciel_dome.gdshader"); sm.set_shader_parameter("traits", preload("res://images/traits.png")); Palettes.regler(sm, pal.ciel); ciel_mat = sm; aurore = _aurores(); sm.set_shader_parameter("aurore", aurore)
	if pal.has("neige"): _neiger(pal.neige)
	if Etat.finesse == 2: var s := Sky.new(); s.sky_material = sm; s.radiance_size = Sky.RADIANCE_SIZE_128; s.process_mode = Sky.PROCESS_MODE_QUALITY; env.sky = s; env.background_mode = Environment.BG_SKY
	else: # dessine en dernier, autour de la camera
		var bo := SphereMesh.new(); bo.radius = 320.0; bo.height = 640.0; bo.radial_segments = 24; bo.rings = 12; dome = MeshInstance3D.new(); dome.mesh = bo; sm.render_priority = 100; dome.material_override = sm; dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dome.custom_aabb = AABB(Vector3.ONE * -900, Vector3.ONE * 1800); add_child(dome)
		env.background_mode = Environment.BG_COLOR; env.background_color = Color(pal.brume)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(pal.amb); env.ambient_light_energy = pal.amb_e
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; env.adjustment_enabled = true; env.adjustment_saturation = 1.08; env.adjustment_contrast = 1.03
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_light_color = Color(pal.brume); env.fog_depth_begin = pal.brume_de; env.fog_depth_end = pal.brume_a; env.fog_density = pal.brume_d; env.fog_sky_affect = 0.0
	we.environment = env; add_child(we)
	soleil = DirectionalLight3D.new(); soleil.rotation_degrees = pal.soleil_r; soleil.light_color = Color(pal.soleil); soleil.light_energy = pal.soleil_e; soleil.shadow_enabled = true; soleil.directional_shadow_max_distance = 70.0; soleil.shadow_blur = 0.6; soleil.shadow_bias = 0.04; soleil.shadow_normal_bias = 1.2; add_child(soleil)
	if Etat.finesse < 2: soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; soleil.directional_shadow_max_distance = [22.0, 24.0 if dense else 30.0][Etat.finesse]; soleil.directional_shadow_fade_start = 0.85
	amb = env.ambient_light_energy; ens = soleil.light_energy

func _aurores() -> Vector3: return Vector3(float(Etat.fait("cristal_v")), float(Etat.fait("cristal_r")), float(Etat.fait("cristal_b"))) if pal.has("aurore") else Vector3.ZERO
func _neiger(n: int) -> void: # quelques flocons, toujours autour d'Ougo
	neige = CPUParticles3D.new(); neige.amount = n; neige.lifetime = 7.0; neige.preprocess = 7.0; neige.local_coords = false; neige.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; neige.emission_box_extents = Vector3(17, 1, 17); neige.direction = Vector3(0.3, -1, 0.1); neige.spread = 14.0; neige.initial_velocity_min = 1.0; neige.initial_velocity_max = 1.9; neige.gravity = Vector3.ZERO; neige.scale_amount_min = 0.6; neige.scale_amount_max = 1.5
	var s := SphereMesh.new(); s.radius = 0.045; s.height = 0.09; s.radial_segments = 6; s.rings = 3; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color("#ffffff"); s.material = mt; neige.mesh = s; neige.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(neige)
func _sol() -> void:
	var mt := ShaderMaterial.new(); mt.shader = preload("res://shaders/terrain.gdshader"); mt.set_shader_parameter("traits", preload("res://images/traits.png"))
	Palettes.regler(mt, pal.sol); mt.set_shader_parameter("raide", d.get("raide", 0.0))
	var corps := StaticBody3D.new(); corps.collision_layer = 1; corps.collision_mask = 0; add_child(corps); terre = corps
	for a in cuit.morceaux:
		var mi := MeshInstance3D.new(); mi.mesh = a; mi.material_override = mt; mi.lod_bias = 1.0 if Etat.finesse == 2 else 0.5; add_child(mi); var c := CollisionShape3D.new(); c.shape = a.create_trimesh_shape(); corps.add_child(c)
	if d.get("sombre", false): # le plafond des grottes, pour Ougo seulement
		var pl := StaticBody3D.new(); pl.collision_layer = 16; pl.collision_mask = 0; add_child(pl); var cp := CollisionShape3D.new(); var sp := BoxShape3D.new(); sp.size = Vector3(cuit.taille, 4, cuit.taille); cp.shape = sp; cp.position.y = float(d.get("plafond", 5.7)) + 2.0; pl.add_child(cp)
	var b: float = minf(d.bord + 1.5, cuit.taille / 2 - 1.0) # murs invisibles au bord du monde
	for v in [Vector3(b, 0, 0), Vector3(-b, 0, 0), Vector3(0, 0, b), Vector3(0, 0, -b)]:
		var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(1 if v.x != 0 else 2 * b, d.get("mur", 60.0), 1 if v.z != 0 else 2 * b); c.shape = s; c.position = v; corps.add_child(c)
	var e := MeshInstance3D.new(); nappe = e; var pm := PlaneMesh.new(); pm.size = Vector2.ONE * cuit.taille; e.mesh = pm; e.position.y = eau; var me := ShaderMaterial.new(); nappe_mat = me; me.shader = preload("res://shaders/eau.gdshader"); if d.has("eau_claire"): var sh := Shader.new(); sh.code = me.shader.code.replace("	ALBEDO = effacer", "	ALPHA = FRONT_FACING ? %.2f : 1.0;\n	ALBEDO = effacer" % d.eau_claire); me.shader = sh   # on voit la baleine a travers
	me.set_shader_parameter("traits", preload("res://images/traits.png")); me.set_shader_parameter("hauteurs", cuit.texture()); me.set_shader_parameter("taille", cuit.taille); me.set_shader_parameter("niveau", eau); e.material_override = me; add_child(e)
	if not pal.eau.is_empty(): me.set_shader_parameter("clair", Color(pal.eau[0])); me.set_shader_parameter("fonce", Color(pal.eau[1]))
	if lave: me.set_shader_parameter("lave", 1.0); me.set_shader_parameter("trait", Color(pal.trait[0])); me.set_shader_parameter("bord", Color(pal.trait[1]))
	flottants = Node3D.new(); flottants.position.y = eau; add_child(flottants)
	if d.bord < 500.0: # au-dela du bord, une page blanche
		var f := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2.ONE * 900; f.mesh = q; f.position.y = eau - (3.2 if not lagon else 8.0); var mf := StandardMaterial3D.new(); mf.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mf.albedo_color = Color(pal.page); f.material_override = mf; add_child(f)

func _libre(p: Vector2, r: float) -> bool:
	for l in d.libre: if p.distance_to(l[0]) < l[1] + r: return false
	for s in plats: if s[0] == null: if p.distance_to(s[1]) < s[2] + maxf(r, 0.3): return false
	for s in plats: if s[0] != null: if (p - s[1]).abs().x < s[0].x / 2.0 + maxf(r, 0.3) and (p - s[1]).abs().y < s[0].y / 2.0 + maxf(r, 0.3): return false
	for g in geants: if p.distance_to(g) < 4.4 + r: return false
	return true
var geants: Array[Vector2] = []; var plats: Array = []   # plats : les mares de sable, ou rien ne pousse
const FEUILLUS := ["arbre_boule", "arbre_dragon", "saule", "paletuvier", "arbre_fougere", "sapin", "parasol", "palmos", "pinpenche", "cocotier"]   # ils s'ouvrent en pointilles devant Ougo
const ROCS := ["stalagmite", "pic", "orgue", "rocstrate", "menhir", "arbremort", "cactusrond", "rocvolcan", "rocsable", "rocneige", "rocher"]   # eux aussi
const MARINS := ["corailbranche", "corailplume", "corailboule", "algue", "etoilemer"]
func _decor() -> void:
	for o in d.objets: if o.g == "geant": geants.append(o.p)
	for o in d.objets: if o.g in ["mare", "sel"]: plats.append([o.get("t"), o.p, o.get("r", 0.0)])
	var r := RandomNumberGenerator.new(); r.seed = 7; var T: float = cuit.taille; var lim: float = minf(d.bord + 4.0, T / 2 - 1)
	var solides := StaticBody3D.new(); solides.collision_layer = 1; solides.collision_mask = 0; add_child(solides); var occ: Array[Vector3] = []
	for n in d.decor:
		var grand: bool = n in ["arbre_boule", "arbre_dragon", "saule", "menhir", "rocher", "stalagmite", "souche", "paletuvier", "arbre_fougere", "sapin", "pic", "rocneige", "parasol", "orgue", "rocvolcan", "palmos", "cactusrond", "rocsable", "cristalorange", "arbremort", "pinpenche", "rocstrate", "cristalplume", "cocotier"]; var rayon: float = {"pinpenche": 1.6, "rocstrate": 1.3, "cristalplume": 0.7, "touffeplume": 0.5, "palmos": 1.4, "cactusrond": 0.8, "rocsable": 1.1, "cristalorange": 0.7, "arbremort": 1.0, "rosesable": 0.5, "osselet": 0.4, "parasol": 1.4, "orgue": 1.5, "rocvolcan": 1.1, "boulemousse": 0.5, "cailloulave": 0.4, "arbre_boule": 1.5, "arbre_dragon": 1.5, "saule": 1.6, "paletuvier": 2.6, "menhir": 0.9, "rocher": 1.1, "stalagmite": 0.6, "souche": 1.3, "arbre_fougere": 1.4, "crosse": 0.5, "sapin": 1.3, "pic": 0.7, "rocneige": 1.1, "buisson": 0.5}.get(n, 0.2); var nage: bool = n in ["nenuphar", "lotus"]; var pieds: bool = n in ["roseau", "paletuvier"]
		var lots := {}; var pose := 0; var essai := 0
		while pose < d.decor[n] and essai < d.decor[n] * 12:
			essai += 1; var p := Vector2(r.randf_range(-lim, lim), r.randf_range(-lim, lim)); var h := cuit.hauteur(p.x, p.y)
			if nage:
				if h > eau - 0.6 or not _libre(p, 0) or cuit.teinte(p.x, p.y).r > 0.3: continue
				h = 0.02
			elif pieds: # les pieds dans l'eau, jamais sur un chenal
				if h > eau - 0.3 or h < eau - 1.15 or not _libre(p, rayon) or cuit.teinte(p.x, p.y).r > 0.15: continue
				if n == "roseau" and Terrain.touffe(p) < 0.10: continue
				if grand:
					var pris := false
					for q in occ: if Vector2(q.x, q.y).distance_to(p) < q.z + rayon: pris = true; break
					if pris: continue
					occ.append(Vector3(p.x, p.y, rayon))
			elif n in MARINS:
				if h > eau - 2.2 or not _libre(p, 0.5) or cuit.pente(p.x, p.y) > 0.5 or cuit.teinte(p.x, p.y).r > 0.4: continue
			else:
				if h < eau + 0.35: continue
				var c := cuit.teinte(p.x, p.y)
				if c.a < 0.6 and n != "pic": continue   # rien ne pousse sur la glace
				if c.r > (0.35 if grand else 0.6) or (c.g > 0.5 and n != "rocher"): continue
				if cuit.pente(p.x, p.y) > (0.55 if grand else 0.75) or not _libre(p, rayon if grand else -1.5 if n in PETITS else 0.0): continue
				if d.get("sombre", false) and h > 3.0 and n != "stalagmite": continue
				if n.begins_with("arbre") or n in ["saule", "sapin", "parasol", "palmos", "pinpenche", "cocotier"]:
					var plat := true
					for a in 8: if absf(cuit.hauteur(p.x + cos(a * 0.785) * 2.6, p.y + sin(a * 0.785) * 2.6) - h) > 1.0: plat = false
					if not plat: continue
				if grand:
					var ok := true
					for q in occ: if Vector2(q.x, q.y).distance_to(p) < q.z + rayon: ok = false; break
					if not ok: continue
					occ.append(Vector3(p.x, p.y, rayon))
			var s := r.randf_range(0.75, 1.3) if n != "herbe" else r.randf_range(0.8, 1.5); pose += 1
			var tr := Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * s), Vector3(p.x, h, p.y)); var cle := Vector2i(floori(p.x / 32.0), floori(p.y / 32.0))
			if Etat.finesse < 2 and n in PETITS: cle = Vector2i(floori(p.x / 20.0), floori(p.y / 20.0)); if pose % 5 > [1, 2][Etat.finesse]: continue   # deux ou trois brins sur cinq
			if Etat.finesse < 2 and n in FEUILLUS: cle = Vector2i(floori(p.x / 14.0), floori(p.y / 14.0))   # par petits bosquets : seul celui qui cache Ougo s'ouvre
			if not lots.has(cle): lots[cle] = []
			lots[cle].append(tr)
			if grand:
				var c := CollisionShape3D.new()
				if n in ["rocher", "rocneige", "rocvolcan", "rocsable", "rocstrate"]: var f := SphereShape3D.new(); f.radius = 1.0 * s; c.shape = f; c.position = tr.origin + Vector3.UP * 0.2
				else: c.shape = Mecanisme.cylindre({"menhir": 0.55, "stalagmite": 0.4, "souche": 0.95, "paletuvier": 0.5, "pic": 0.5, "orgue": 1.0, "cactusrond": 0.55, "cristalorange": 0.5}.get(n, 0.35) * s, 3.0 if n != "souche" else 2.0); c.position = tr.origin + Vector3.UP * (1.5 if n != "souche" else -0.15)
				solides.add_child(c)
		var ma: Mesh = Modele.maillage(n) if Etat.finesse == 2 else Modele.allege(Modele.maillage(n), mini(2 if dense and n in FEUILLUS else 2 - Etat.finesse, {"pissenlit": 1, "herbelongue": 0, "herbedoree": 0, "fleurbraise": 1, "herbesable": 0, "fleursable": 1}.get(n, 2))); var vent: float = {"pinpenche": 0.012, "touffeplume": 0.05, "algue": 0.09, "corailplume": 0.03, "cocotier": 0.012, "pissenlit": 0.05, "herbelongue": 0.06, "herbe": 0.05, "fougere": 0.025, "fleur": 0.05, "arbre_boule": 0.012, "arbre_dragon": 0.008, "saule": 0.012, "arbre_fougere": 0.014, "crosse": 0.02, "clochette": 0.035, "roseau": 0.03, "paletuvier": 0.008, "sapin": 0.006, "brindille": 0.05, "perceneige": 0.04, "parasol": 0.008, "herbedoree": 0.05, "fleurbraise": 0.04, "herbesable": 0.05, "fleursable": 0.04, "palmos": 0.007}.get(n, 0.0); var petit: bool = n in PETITS; var brille: float = 0.75 if n == "lueurs" else 0.0
		for cle in lots:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = ma; mm.instance_count = lots[cle].size()
			for i in lots[cle].size(): mm.set_instance_transform(i, lots[cle][i])
			var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = Modele.mat(vent, brille, 0.0 if petit else 0.022, 0.0, n in FEUILLUS or n in ROCS); mi.set_meta("plante", n); (flottants if nage else self).add_child(mi)
			if Etat.finesse < 2 and n in FEUILLUS: Modele.ouvrable(mi, Modele.mat(vent, brille, 0.022)); mi.set_meta("loin", Modele.mat(vent, brille, 0.0)); mi.set_meta("boite", mi.global_transform * mi.get_aabb()); mi.lod_bias = 0.5 if dense else 1.0
			elif Etat.finesse < 2 and n in ROCS: Modele.ouvrable(mi, Modele.mat(vent, brille, 0.022))
			if petit: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = [34.0, 42.0, 62.0][Etat.finesse]; mi.visibility_range_end_margin = 6.0
			elif Etat.finesse < 2 and n in ["fougere", "champignon", "crosse", "clochette", "roseau", "lotus", "buisson", "boulemousse", "cailloulave", "osselet", "rosesable", "touffeplume"]: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = [60.0, 45.0 if dense else 80.0][Etat.finesse]; mi.visibility_range_end_margin = 8.0; _encre_pres(mi, vent, brille)
			elif n in MARINS: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = [44.0, 52.0, 70.0][Etat.finesse]; mi.visibility_range_end_margin = 6.0
			elif Etat.finesse < 2: Modele.ombre_simple(mi)

func _camp(o: Dictionary, p: Vector3) -> void:
	if Etat.fait(o.id): return
	camps[o.id] = o.n
	for i in o.n:
		var b := Bete.new(); b.m = self; b.id = o.get("m", "griffouille"); b.ami = false; b.copie = false; b.camp = o.id; b.garde = o.get("r", 12.0); var a: float = i * TAU / float(o.n) + 0.5; b.position = p + Vector3(cos(a), 0, sin(a)) * ((2.6 if not o.has("r") else 1.0) if o.n > 1 else 0.0); b.position.y = maxf(cuit.hauteur(b.position.x, b.position.z), eau) + (1.4 if b.id == "grimouche" else 0.2); add_child(b)
func vaincue(b: Bete) -> void:
	if not camps.has(b.camp): return   # les Grignotes du Cerf ne gardent rien
	camps[b.camp] -= 1
	if camps[b.camp] <= 0: Etat.faire(b.camp); Sons.jouer("resolu", b.global_position)
	if randf() < 0.5 and Etat.vie < Etat.vie_max: Etat.vie += 1; Etat.change.emit()
func est_actif(i: String) -> bool: return etats.get(i, false) or Etat.fait(i)
func hauteur(x: float, z: float) -> float: return cuit.hauteur(x, z)
var portes: Array = []; var portes_lues := false
func mur(x: float, z: float) -> float: # ce que la vue ne traverse pas : le relief, et les grandes portes, qui sont posees dans un creux de la falaise
	var y: float = cuit.hauteur(x, z)
	if not portes_lues:
		portes_lues = true
		for o in d.objets: if o.g == "passage": var a: float = o.get("a", 0.0); portes.append([o.p, Vector2(sin(a), cos(a)), float(o.get("s", 1.0)), cuit.hauteur(o.p.x + sin(a), o.p.y + cos(a))])
	for p: Array in portes:
		var e: Vector2 = Vector2(x, z) - p[0]; if absf(e.x) > 7.0 or absf(e.y) > 7.0: continue
		var f := e.dot(p[1]); if f < 0.45 * p[2] and f > -4.0 and absf(e.dot(Vector2(p[1].y, -p[1].x))) < 2.5 * p[2]: y = maxf(y, p[3] + 5.0 * p[2])
	return y
func colle(p: Vector3) -> bool: # une pente abrupte ou le traineau garde le contact, au lieu de s'envoler a son bord
	var x := get_tree().get_first_node_in_group("glisse") as MecaGlisse; return x != null and x.colle(p)
func vers_piste() -> float: # en traineau sur la Tres Grande Glissade, la vue tourne avec la piste
	var x := get_tree().get_first_node_in_group("glisse") as MecaGlisse; return x.vers() if x and heros else INF
func barre(pied: Vector3, vue: Vector3, marge := 0.45) -> bool: # une porte fermee, une grille, un tronc geant entre la tete d'Ougo et la vue. Un poteau ou un petit arbre ne compte pas
	var u := pied + Vector3.UP * 1.3; var q := PhysicsRayQueryParameters3D.create(u, vue + (vue - u).normalized() * marge, 1); var non: Array[RID] = []
	for i in 5:
		q.exclude = non; var t := get_world_3d().direct_space_state.intersect_ray(q)
		if t.is_empty(): return false
		if (t.collider as Object).has_meta("mur"): return true
		non.append(t.rid)
	return false
func sur_glace(p: Vector3) -> bool: # le sol gele, ou une plaque de glace fine
	if cuit.glace(p.x, p.z) and absf(p.y - cuit.hauteur(p.x, p.z)) < 0.35: return true
	for f in get_tree().get_nodes_in_group("fine"): if f.sous(p): return true
	return false
func vent(p: Vector3) -> Vector3: # ce qui pousse Ougo en ce moment
	var v := Vector3.ZERO; for x in get_tree().get_nodes_in_group("vents"): v += x.souffle(p)
	return v
func rafale(p: Vector3) -> float: # la force du vent, abri ou pas : pour les fanions
	for x in get_tree().get_nodes_in_group("vents"): if x is MecaToundra and x.dedans(p): return x.force()
	return 0.0
func sommet(p: Vector3, y0: float, y1: float) -> float: # dessus du premier sol entre y0 (haut) et y1 (bas), ou -99
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x, y0, p.z), Vector3(p.x, y1, p.z), 1 | 4)); return r.position.y if r and r.normal.y > 0.35 else -99.0
func creer_pont(a: Vector3, b: Vector3) -> Pont: var o := Pont.new(); o.m = self; o.a = a; o.b = b; add_child(o); return o
func secousse(f: float) -> void: jeu.secousse = maxf(jeu.secousse, f)
func creer_copie(id: String, p: Vector3, a: float, copie := true) -> Node3D:
	var o: Node3D
	if Empreintes.TOUT[id].get("bete", false): o = Bete.new()
	elif id in ["glacon", "traineau", "chouette"]: o = ObjetToundra.new()
	elif id in ["tortue", "piment", "geyser"]: o = ObjetVolcan.new()
	elif id in ["grillon", "os", "coquille"]: o = ObjetDesert.new()
	elif id in ["marcheur", "orage", "miroir"]: o = ObjetPlateau.new()
	elif id in ["bulle", "crabe", "nautile"]: o = ObjetArchipel.new()
	elif id in ["eventail", "nuagedodu", "oeufballon"]: o = ObjetFalaises.new()
	else: o = Objet.new()
	o.m = self; o.id = id; o.copie = copie; o.position = p + Vector3.UP * 0.03; o.rotation.y = a; add_child(o); return o
func brulant(p: Vector3) -> bool: return lave and cuit.hauteur(p.x, p.z) < eau - 0.25   # la lave est sous ce point
func plouf(p: Vector3, f := 1.0) -> void: Sons.jouer("lave" if lave else ("pouf_mer" if nues else "plouf"), p, f); eclaboussure(Vector3(p.x, eau, p.z), goutte)
var dits := {}
func astuce(cle: String, texte: String) -> void: if not dits.has(cle): dits[cle] = true; hud.toast(texte)   # une seule fois par visite
func poussiere(p: Vector3) -> void: eclaboussure(p, Color("#ffe0b0"), 6)
func eclaboussure(p: Vector3, c := Color("#ff6a20"), n := 14) -> void:
	var g := CPUParticles3D.new(); g.amount = n; g.one_shot = true; g.explosiveness = 0.95; g.lifetime = 0.7; g.direction = Vector3.UP; g.spread = 75; g.initial_velocity_min = 2.0; g.initial_velocity_max = 5.0; g.gravity = Vector3(0, -11, 0); g.scale_amount_min = 0.5; g.scale_amount_max = 1.4
	var k := Curve.new(); k.add_point(Vector2(0, 1)); k.add_point(Vector2(1, 0)); g.scale_amount_curve = k; var s := SphereMesh.new(); s.radius = 0.08; s.height = 0.16; s.radial_segments = 8; s.rings = 4; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = c; s.material = mt; g.mesh = s
	add_child(g); g.global_position = p; g.emitting = true; g.finished.connect(g.queue_free)

func _process(dt: float) -> void:
	if heros == null: return
	if Etat.finesse < 2 and Engine.get_process_frames() % 3 == 0: ouvrir()
	if Etat.finesse < 2: eclairer()
	var v := 0.0; var p := Vector2(heros.global_position.x, heros.global_position.z)
	for z in d.get("noirs", []): v = maxf(v, (1.0 - smoothstep(z[1] - 2.5, z[1] + 1.0, p.distance_to(z[0]))) * (0.4 if est_actif(z[2]) else 1.0))
	v = maxf(v, penombre)
	if neige: neige.global_position = heros.global_position + Vector3(-1.5, 8.0, -0.5)
	if pal.has("aurore"): var au := _aurores(); if aurore != au: aurore = aurore.move_toward(au, dt * 0.35); ciel_mat.set_shader_parameter("aurore", aurore)
	if lagon: _sous_l_eau(dt)
	noir = lerpf(noir, v, minf(1.0, dt * 3.0)); env.ambient_light_energy = amb * (1.0 - noir * 0.86); soleil.light_energy = ens * (1.0 - noir * 0.93)
	for k in blanc_r.size():
		var b: Array = d.blancs[k]
		if Etat.fait(b[2]) and blanc_r[k] > 0.0: blanc_r[k] = maxf(0.0, blanc_r[k] - dt * (14.0 if b[2] == "blanc" else 5.0)); RenderingServer.global_shader_parameter_set(BLANCS[k], Vector4(b[0].x, 0, b[0].y, blanc_r[k]))

func _encre_pres(g: GeometryInstance3D, vent_: float, brille: float) -> void: # terre chargee : ces plantes perdent leur trait d'encre au loin
	if not dense: return
	g.set_meta("encre", g.material_override); g.set_meta("nu", Modele.mat(vent_, brille, 0.0)); g.add_to_group("encres")
const AUTOUR: Array[Vector3] = [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, -1, 0), Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(0.58, 0.58, 0.58), Vector3(-0.58, 0.58, 0.58), Vector3(0.58, -0.58, 0.58), Vector3(-0.58, -0.58, 0.58), Vector3(0.58, 0.58, -0.58), Vector3(-0.58, 0.58, -0.58), Vector3(0.58, -0.58, -0.58), Vector3(-0.58, -0.58, -0.58)]
func _cache(b: AABB, t: Transform3D, me: Mesh, rais: Array[PackedVector3Array], o: Vector3, u: Vector3, bas: float) -> bool: # cette piece cache-t-elle Ougo, ou touche-t-elle presque la vue ?
	var pres := b.grow(4.6).has_point(o); var devant := b.grow(1.5).intersects_segment(o, u) != null
	if not pres and not devant: return false
	var tm := me.generate_triangle_mesh(); if tm == null: return true
	var i := t.affine_inverse()
	if devant: for r in rais: var d1 := tm.intersect_segment(i * r[0], i * r[1]); if not d1.is_empty() and (t * (d1.position as Vector3)).y > bas: return true
	if pres: for v in AUTOUR: if not tm.intersect_segment(i * o, i * (o + v * 4.6)).is_empty(): return true
	return false
const LAMPES := 6
var allumees := LAMPES
func eclairer() -> void: # casque seul : les six lampes les plus proches de la vue, donnees aux shaders ; les autres s'effacent avant de ceder leur place
	var c: Camera3D = get_viewport().get_camera_3d(); if c == null: return
	var o := c.global_position; var l := []
	for g: OmniLight3D in get_tree().get_nodes_in_group("lampes"):
		if g.get_world_3d() != get_world_3d(): continue
		RenderingServer.instance_set_scenario(g.get_instance(), RID())
		if g.is_visible_in_tree() and g.light_energy > 0.005: l.append([g.global_position.distance_to(o), g])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var loin: float = l[LAMPES][0] if l.size() > LAMPES else 90.0
	for i in LAMPES:
		if i < l.size():
			var g: OmniLight3D = l[i][1]; var p := g.global_position; var t := g.light_color.srgb_to_linear() * g.light_energy; var f := 1.0 - smoothstep(loin - 4.0, loin, l[i][0])
			RenderingServer.global_shader_parameter_set("lampe%d" % i, Vector4(p.x, p.y, p.z, 1.0 / (g.omni_range * g.omni_range))); RenderingServer.global_shader_parameter_set("lueur%d" % i, Vector4(t.r, t.g, t.b, f))
		elif i < allumees: RenderingServer.global_shader_parameter_set("lampe%d" % i, Vector4(0, 0, 0, 1e6)); RenderingServer.global_shader_parameter_set("lueur%d" % i, Vector4.ZERO)
	allumees = mini(l.size(), LAMPES)
func ouvrir() -> void: # les feuillages tout pres de la vue, ou entre elle et Ougo, recoivent la matiere qui s'ouvre ; tous les autres restent pleins
	var c: Camera3D = jeu.vr.cam if jeu.vr else jeu.cam
	if c == null: return
	var o := c.global_position; var u := heros.global_position + Vector3.UP * 0.9; var non: bool = jeu.premiere_personne; var ms := Time.get_ticks_msec()
	# la matiere trouee coute si cher qu'on ne se contente pas des boites : on lance des rayons, vers Ougo et tout autour de la vue
	var rais: Array[PackedVector3Array] = []; var l := u - o
	if not non and l.length() > 1.5:
		var n := l.normalized(); var x := n.cross(Vector3.UP if absf(n.y) < 0.95 else Vector3.RIGHT).normalized(); var y := x.cross(n); var fin := u - n * 0.8; rais.append(PackedVector3Array([o, fin]))
		for q in 12: var a := q * TAU / 6.0 + (0.5 if q > 5 else 0.0); var e := (x * cos(a) + y * sin(a)) * (1.45 if q > 5 else 0.75); rais.append(PackedVector3Array([o + e * 0.3, fin + e]))
	var bas := u.y - 0.8
	for g: GeometryInstance3D in get_tree().get_nodes_in_group("ouvrables"):
		if g.material_override != g.get_meta("ouvre") and g.material_override != g.get_meta("plein") and not (g.has_meta("loin") and g.material_override == g.get_meta("loin")): continue
		var ouvert := false
		if not non:
			if g is MultiMeshInstance3D: # il ne bouge pas : ses boites sont gardees
				if not g.has_meta("pieces"):
					var mm: MultiMesh = g.multimesh; var l2 := []; for q in mm.instance_count: var t: Transform3D = g.global_transform * mm.get_instance_transform(q); l2.append([t * mm.mesh.get_aabb(), t])
					g.set_meta("pieces", l2)
				for q: Array in g.get_meta("pieces"): if _cache(q[0], q[1], g.multimesh.mesh, rais, o, u, bas): ouvert = true; break
			elif g is MeshInstance3D and g.is_visible_in_tree(): ouvert = _cache(g.global_transform * g.get_aabb(), g.global_transform, g.mesh, rais, o, u, bas)
		if ouvert: g.set_meta("vu", ms)
		elif not non and ms - int(g.get_meta("vu", -9999)) < 400: ouvert = true   # il reste ouvert un instant : sinon il clignoterait au bord
		var m: Material = g.get_meta("ouvre" if ouvert else "loin" if dense and g.has_meta("loin") and not (g.get_meta("boite") as AABB).grow(45.0).has_point(o) else "plein")   # au loin, le trait d'encre des arbres est plus fin qu'un point : on ne le dessine plus
		if g.material_override != m: g.material_override = m
	if dense and Engine.get_process_frames() % 12 == 0:
		for g: GeometryInstance3D in get_tree().get_nodes_in_group("encres"): # le trait d'encre des plantes basses, seulement pres de la vue
			if not g.has_meta("boite"): g.set_meta("boite", g.global_transform * g.get_aabb())
			var k: AABB = g.get_meta("boite"); g.material_override = g.get_meta("encre" if k.grow(18.0).has_point(o) else "nu")
func courant(p: Vector3) -> Vector3: # le plus fort des courants qui passent ici
	var r := Vector3.ZERO; if not lagon: return r
	for f: Node3D in get_tree().get_nodes_in_group("flots"): var v: Vector3 = f.pousse_en(p); if v.length() > r.length(): r = v
	return r
func _sous_l_eau(dt: float) -> void: # la vue passe sous la surface : brume bleue et courte, et la nappe vue d'en dessous
	var c := get_viewport().get_camera_3d(); if c == null: return
	nappe.visible = not (heros.sous and c.global_position.y > eau)   # casque, vue maquette : on regarde Ougo a travers la surface
	var but := 1.0 if c.global_position.y < eau else 0.0; if absf(sous_vue - but) > 0.001: sous_vue = move_toward(sous_vue, but, dt * 4.0)
	elif sous_vue == but and env.has_meta("sous") and env.get_meta("sous") == but: return
	env.set_meta("sous", sous_vue); env.fog_light_color = Color(pal.brume).lerp(Color(pal.get("fond", "#2f9fc8")), sous_vue); env.fog_depth_begin = lerpf(pal.brume_de, 5.0, sous_vue); env.fog_depth_end = lerpf(pal.brume_a, 46.0, sous_vue); env.fog_density = lerpf(pal.brume_d, 0.96, sous_vue); env.fog_sky_affect = sous_vue
	if dome: dome.visible = sous_vue < 0.5
	env.background_color = env.fog_light_color   # casque seul : le ciel est une boule dessinee, on l'eteint sous l'eau
# ------------------------------------------------------------ l'eau monte et descend
func _physics_process(dt: float) -> void:
	if heros == null: return
	Vent.passe(self, dt); Chant.passe(self, dt); if voiles: _user(dt)
	var but: float = d.eau_basse if basse else d.eau
	if not is_equal_approx(eau, but): _niveau(move_toward(eau, but, dt * 0.8))
func _niveau(y: float) -> void: eau = y; nappe.position.y = y; nappe_mat.set_shader_parameter("niveau", y); flottants.position.y = y
func maree(b: bool) -> void:
	if b == basse or not d.has("eau_basse"): return
	basse = b; Sons.jouer("maree", heros.global_position); secousse(0.8)
func maree_vite(b: bool) -> void: basse = b; _niveau(d.eau_basse if b else d.eau)

# ------------------------------------------------------------ le desert : ou la peinture tient, et le sable qui danse
func _zone(z: Dictionary, p: Vector3) -> bool: var q := Vector2(p.x, p.z) - (z.p as Vector2); return q.length() < z.r if z.has("r") else absf(q.x) < z.t.x / 2.0 and absf(q.y) < z.t.y / 2.0
func refus(id: String, p: Vector3, pose_faite := false) -> String: # pourquoi la peinture ne tient pas ici ; vide si elle tient
	if id == "geyser" and mare_sous(p): return "Il lui faut de la roche !"
	for z in d.get("refus", []): if p.y > z.get("bas", -99.0) and heros.global_position.y < z.get("dessous", 1e9) and not (pose_faite and z.has("dessous")) and _zone(z, p) and not z.get("sauf", []).any(func(s: Dictionary) -> bool: return _zone(s, p) and s.get("id", id) == id): return z.txt
	return ""
func _user(dt: float) -> void: # sur le sel, une peinture blanchit et s'efface en deux secondes
	if not d.get("sel", false): return
	for o in heros.copies.duplicate():
		if not is_instance_valid(o) or o is Pont or o.mort or o.id in ["ptero", "luciole", "chouette", "oeufballon", "nuagedodu"]: continue
		var s: float = o.get_meta("sel", 0.0); var use := refus(o.id, o.global_position, true) != ""; if not use and s == 0.0: continue
		s = s + dt if use else 0.0; o.set_meta("sel", s); Modele.param(o.corps, "pale", clampf(s / 2.0, 0.0, 1.0))
		if s > 2.0: heros.copies.erase(o); Sons.jouer("sel", o.global_position); if heros.lie == o: heros.lacher()
		if s > 2.0: o.effacer(); astuce("sel", d.get("sel_dit", "Le sel a mangé la peinture !"))
func mare_sous(p: Vector3) -> MecaDesert:
	for x in get_tree().get_nodes_in_group("mares"): if x.dans(p) and p.y > x.global_position.y - 0.7 and p.y < x.global_position.y + 1.7: return x
	return null
func danse_en(p: Vector3) -> bool: var x: MecaDesert = mare_sous(p); return x != null and x.danse
# ------------------------------------------------------------ gardiens et habitants : chaque terre a ses textes
func boss_fini() -> void: Sons.musique(d.get("musique_fin", d.musique)); etats["fin"] = true; region.gardien_soigne(self)
func plus_tard(s: float, f: Callable) -> void: get_tree().create_timer(s, false).timeout.connect(func() -> void: if is_inside_tree(): f.call())
func parler(x: Mecanisme) -> void:
	if x.visage: x.visage.joie(1.1)   # content de te voir
	hud.parler(x.d.nom, region.parler(self, x))
