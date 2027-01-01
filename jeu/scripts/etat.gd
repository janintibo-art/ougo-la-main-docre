extends Node
# Tout ce que la partie retient, avec la sauvegarde.
signal change
signal message(texte: String, icone: String)
const FICHIER := "user://partie.json"
var connus: Array = []        # empreintes memorisees
var choisi := 0
var favoris: Array = []       # le changement rapide ne passe que par elles ; sans favorite, par toutes
var ocre_max := 3
var vie_max := 4
var vie := 4
var ambres := 0
var faits := {}               # tout ce qui est resolu, par identifiant
var region := "vallee"
var pos := Vector3.ZERO
var joue := 0.0
var fichier := FICHIER
var finesse := 2              # 2 : PC, tout est affiche ; 1 : Quest 3 seul ; 0 : Quest 2 seul (moins d'herbe, ombres plus simples)
var reglages := {"son": 0.8, "musique": 0.6, "souris": 1.0, "vr_doux": true, "vr_tourne": false, "vr_halo": true, "vr_taille": 0.5, "net": true}   # net : casque seul, toute la vue est fine ; sinon les bords sont allégés pour aller plus vite

func _ready() -> void:
	if OS.has_feature("quest"): finesse = 0 if OS.get_model_name().to_lower().contains("quest 2") else 1
	if OS.has_environment("FINESSE"): finesse = clampi(int(OS.get_environment("FINESSE")), 0, 2)   # pour voir sur PC ce que montre un Quest
	if finesse < 2: Engine.max_physics_steps_per_frame = 3; get_viewport().mesh_lod_threshold = [5.0, 3.0][finesse]; RenderingServer.directional_shadow_atlas_set_size([1024, 2048][finesse], true); RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_HARD if finesse == 0 else RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW)
	reglages.net = finesse != 0   # le Quest 2 a moins de force : il garde les bords allégés
	if FileAccess.file_exists("user://reglages.json"):
		var r: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://reglages.json"))
		if r is Dictionary: regler(r)
func regler(r: Dictionary) -> void: # ne prend que ce qui a le bon genre : un fichier abime ne casse rien
	for k in reglages:
		if reglages[k] is bool: if r.get(k) is bool: reglages[k] = r[k]
		if reglages[k] is float and _nombre(r.get(k)): reglages[k] = clampf(r[k], 0.0, 1.0)

func neuf() -> void:
	connus = []; favoris = []; choisi = 0; ocre_max = 3; vie_max = 4; vie = 4; ambres = 0; faits = {}; region = "vallee"; pos = Vector3.ZERO; joue = 0.0; change.emit()

func fait(id: String) -> bool: return faits.has(id)
func faire(id: String) -> void:
	if id != "" and not faits.has(id): faits[id] = true; change.emit()

func apprendre(id: String) -> bool:
	if connus.has(id): return false
	connus.append(id); choisi = connus.size() - 1; change.emit(); return true

func courant() -> String: return "" if connus.is_empty() else str(connus[choisi % connus.size()])
func voisine(n: int) -> String: # celle d'apres (1) ou d'avant (-1) au changement rapide
	var l := connus if favoris.is_empty() else favoris; if l.is_empty(): return ""
	var i := l.find(courant()); return l[(0 if n > 0 else l.size() - 1) if i < 0 else posmod(i + n, l.size())]
func tourner(n: int) -> void:
	var v := voisine(n); if v != "" and v != courant(): choisi = connus.find(v); change.emit()
func favori(id: String) -> bool: # met ou enleve ; vrai si elle vient d'etre mise
	if favoris.has(id): favoris.erase(id); change.emit(); return false
	favoris.append(id); change.emit(); return true

func mains() -> int:
	var n := 0
	for c in ["rouge", "jaune", "bleue"]: n += int(faits.has("main_" + c))
	return n

# ------------------------------------------------------------ la sauvegarde : ecrite a cote, relue, puis mise en place ; l'avant-derniere reste en secours
var secouru := ""             # ce que la derniere lecture a du faire : "", "secours" (la precedente), "repare" (des morceaux manquaient)
const PLACES := 4             # quatre parties cote a cote ; la premiere garde le nom d'avant : les vieilles parties sont toujours la
var place := 1
func ici() -> String: return fichier if place == 1 else "%s_%d.json" % [fichier.get_basename(), place]
func _a_cote(quoi: String) -> String: return ici().get_basename() + "." + quoi + ".json"
func sur(p: int, quoi: Callable) -> Variant: # regarde une autre place, puis revient
	var avant := place; place = p; var r: Variant = quoi.call(); place = avant; return r
func prises() -> Array: return range(1, PLACES + 1).filter(func(p: int) -> bool: return sur(p, existe))
func libre() -> int: # 0 : tout est pris
	for p in range(1, PLACES + 1): if not sur(p, existe): return p
	return 0
func apercu(p: int) -> Dictionary: # ce que dit le fichier d'une place, sans y toucher ; vide s'il est illisible
	return sur(p, func() -> Dictionary:
		for f in [ici(), _a_cote("neuve"), _a_cote("secours")]: var d := _lire(f); if _saine(d): return d
		return {})
func derniere() -> int: # la partie jouee en dernier
	var mieux := place; var quand := -1.0
	for p: int in prises():
		var q := float(sur(p, _quand)); if q > quand or (q == quand and p == place): quand = q; mieux = p
	return mieux
func _quand() -> float:
	var d := apercu(place); if _nombre(d.get("quand")): return d.quand
	return float(FileAccess.get_modified_time(ici())) if FileAccess.file_exists(ici()) else 0.0
func sauver() -> bool:
	var neuve := _a_cote("neuve"); var f := FileAccess.open(neuve, FileAccess.WRITE); if f == null: return false
	f.store_string(JSON.stringify({"v": 1, "connus": connus, "favoris": favoris, "choisi": choisi, "ocre_max": ocre_max, "vie_max": vie_max, "vie": vie, "ambres": ambres, "faits": faits, "region": region, "pos": [pos.x, pos.y, pos.z], "joue": joue, "quand": Time.get_unix_time_from_system()})); f.close()
	if not _saine(_lire(neuve)): return false   # disque plein, ecriture coupee : l'ancienne partie ne bouge pas
	var avait := _saine(_lire(ici())); if avait and DirAccess.rename_absolute(ici(), _a_cote("secours")) != OK: return false
	if DirAccess.rename_absolute(neuve, ici()) == OK: return true
	if avait: DirAccess.copy_absolute(_a_cote("secours"), ici())   # la mise en place a rate : la partie d'avant reprend sa place
	return false
func existe() -> bool: return FileAccess.file_exists(ici()) or FileAccess.file_exists(_a_cote("secours")) or _saine(_lire(_a_cote("neuve")))
func oublier() -> void: for f in [ici(), _a_cote("secours"), _a_cote("neuve"), _a_cote("abimee")]: if FileAccess.file_exists(f): DirAccess.remove_absolute(f)
func _lire(f: String) -> Dictionary:
	if not FileAccess.file_exists(f): return {}
	var j := JSON.new(); return j.data if j.parse(FileAccess.get_file_as_string(f)) == OK and j.data is Dictionary else {}
func _nombre(x: Variant) -> bool: return (x is float or x is int) and is_finite(x)
func _terre(x: Variant) -> bool: return x is String and x.is_valid_identifier() and ResourceLoader.exists("res://scripts/regions/%s.gd" % x)
func _place(x: Variant) -> bool: return x is Array and x.size() == 3 and x.all(func(q: Variant) -> bool: return _nombre(q) and absf(q) < 1000.0)
func _saine(d: Dictionary) -> bool:
	return d.get("connus") is Array and d.get("faits") is Dictionary and _terre(d.get("region")) and _place(d.get("pos")) and ["choisi", "ocre_max", "vie_max", "vie", "ambres"].all(func(k: String) -> bool: return _nombre(d.get(k)))
func charger() -> bool: # la partie, sinon la precedente, sinon ce qu'on peut sauver du fichier abime
	secouru = ""; var d := _lire(ici()); if not FileAccess.file_exists(ici()): d = _lire(_a_cote("neuve"))   # coupure juste avant la mise en place : la plus recente est encore a cote
	if not _saine(d):
		if FileAccess.file_exists(ici()): DirAccess.copy_absolute(ici(), _a_cote("abimee"))   # gardee a part : rien n'est jete
		var s := _lire(_a_cote("secours"))
		if _saine(s): d = s; secouru = "secours"
		elif d.get("connus") is Array and d.get("faits") is Dictionary: secouru = "repare"
		elif s.get("connus") is Array and s.get("faits") is Dictionary: d = s; secouru = "repare"
		else: return false
	var n := func(k: String, defaut: int, mini_: int, maxi_: int) -> int: return clampi(int(d[k]), mini_, maxi_) if _nombre(d.get(k)) else defaut
	connus = []
	for c in d.connus: if c is String and Empreintes.TOUT.has(c) and not connus.has(c): connus.append(c)
	favoris = []; if d.get("favoris") is Array: for c in d.favoris: if connus.has(c) and not favoris.has(c): favoris.append(c)
	faits = d.faits; choisi = n.call("choisi", 0, 0, 9999); ocre_max = n.call("ocre_max", 3, 3, 99); vie_max = n.call("vie_max", 4, 4, 99); vie = clampi(n.call("vie", vie_max, 0, 99), 2, vie_max); ambres = n.call("ambres", 0, 0, 99999); joue = float(d.joue) if _nombre(d.get("joue")) else 0.0
	region = d.region if _terre(d.get("region")) else "vallee"; var o: Vector3 = Monde.donnees(region).depart; pos = o
	if region == d.get("region") and _place(d.get("pos")): pos = Vector3(d.pos[0], d.pos[1], d.pos[2])
	var bord: float = Monde.donnees(region).get("taille", 160.0) / 2.0 + 2.0; if absf(pos.x) > bord or absf(pos.z) > bord: pos = o   # hors de la carte : on reprend a l'entree
	change.emit(); return true
func garder_reglages() -> void:
	var f := FileAccess.open("user://reglages.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(reglages))
