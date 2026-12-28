extends Node
# Tout ce que la partie retient, avec la sauvegarde.
signal change
signal message(texte: String, icone: String)
const FICHIER := "user://partie.json"
var connus: Array = []        # empreintes memorisees
var choisi := 0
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
var reglages := {"son": 0.8, "musique": 0.6, "souris": 1.0, "vr_doux": true, "vr_tourne": false}

func _ready() -> void:
	if OS.has_feature("quest"): finesse = 0 if OS.get_model_name().to_lower().contains("quest 2") else 1
	if OS.has_environment("FINESSE"): finesse = clampi(int(OS.get_environment("FINESSE")), 0, 2)   # pour voir sur PC ce que montre un Quest
	if finesse < 2: Engine.max_physics_steps_per_frame = 3; get_viewport().mesh_lod_threshold = [5.0, 3.0][finesse]; RenderingServer.directional_shadow_atlas_set_size([1024, 2048][finesse], true); RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_HARD if finesse == 0 else RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW)
	if FileAccess.file_exists("user://reglages.json"):
		var r: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://reglages.json"))
		if r is Dictionary: reglages.merge(r, true)

func neuf() -> void:
	connus = []; choisi = 0; ocre_max = 3; vie_max = 4; vie = 4; ambres = 0; faits = {}; region = "vallee"; pos = Vector3.ZERO; joue = 0.0; change.emit()

func fait(id: String) -> bool: return faits.has(id)
func faire(id: String) -> void:
	if id != "" and not faits.has(id): faits[id] = true; change.emit()

func apprendre(id: String) -> bool:
	if connus.has(id): return false
	connus.append(id); choisi = connus.size() - 1; change.emit(); return true

func courant() -> String: return "" if connus.is_empty() else str(connus[choisi % connus.size()])
func tourner(n: int) -> void:
	if connus.size() > 1: choisi = posmod(choisi + n, connus.size()); change.emit()

func mains() -> int:
	var n := 0
	for c in ["rouge", "jaune", "bleue"]: n += int(faits.has("main_" + c))
	return n

func sauver() -> void:
	var f := FileAccess.open(fichier, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"v": 1, "connus": connus, "choisi": choisi, "ocre_max": ocre_max, "vie_max": vie_max, "vie": vie, "ambres": ambres, "faits": faits, "region": region, "pos": [pos.x, pos.y, pos.z], "joue": joue}))
func existe() -> bool: return FileAccess.file_exists(fichier)
func charger() -> bool:
	if not existe(): return false
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(fichier))
	if not d is Dictionary or not d.has("pos"): return false
	connus = []
	for c in d.connus: if Empreintes.TOUT.has(c): connus.append(c)
	choisi = int(d.choisi); ocre_max = int(d.ocre_max); vie_max = int(d.vie_max); vie = maxi(int(d.vie), 2); ambres = int(d.ambres); faits = d.faits; region = d.region; joue = float(d.get("joue", 0))
	pos = Vector3(d.pos[0], d.pos[1], d.pos[2]); change.emit(); return true
func garder_reglages() -> void:
	var f := FileAccess.open("user://reglages.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(reglages))
