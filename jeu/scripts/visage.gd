class_name Visage extends Node
# Des yeux qui clignent, et qui rient. Les paupieres sont deux petites pieces posees sur les yeux, montrees seulement quand il le faut.
const TOUS := ["tete", Vector3(0.135, 0.330, 0.315), Vector3(0.049, 0.070, 0.031)]   # la tete commune des villageois
const PEAUX := {"ougo": "#f5a978", "bassine": "#eda77f", "bourdon": "#e2a175", "bigorneau": "#8a5236", "pilou": "#d99a6c", "nacre": "#6f3f2a", "braisette": "#f2ab81", "chasseur": "#aa653d", "floc": "#e2a175", "flocon": "#905638", "givre": "#db9b78", "goutte": "#cb8b6c", "meme": "#db8e63", "moufle": "#c57a4d", "pepin": "#905638", "pip": "#c57a4d", "roselin": "#aa653d", "seve": "#b67149", "grondin": "#c98a62", "caillette": "#8a5236", "tempo": "#5f3524", "croquis": "#e0a078", "rature": "#8f5a3c", "gribouillon": "#f0b890"}
const AUTRES := {   # piece, centre d'un oeil, demi-tailles, peau
	"ficelle": ["tete", Vector3(0.093, 0.328, 0.291), Vector3(0.074, 0.103, 0.039), "#ecb16d"], "grain": ["tete", Vector3(0.096, 0.302, 0.301), Vector3(0.062, 0.076, 0.026), "#cb835a"],
	"ploum": ["tete", Vector3(0.070, 0.207, 0.203), Vector3(0.057, 0.071, 0.028), "#9a6240"], "rondine": ["tete", Vector3(0.103, 0.316, 0.300), Vector3(0.074, 0.089, 0.036), "#95583b"],
	"rotule": ["tete", Vector3(0.116, 0.284, 0.271), Vector3(0.043, 0.060, 0.027), "#cb8b62"], "suie": ["tete", Vector3(0.135, 0.330, 0.315), Vector3(0.061, 0.086, 0.038), "#e2a175"],
	"vertige": ["tete", Vector3(0.099, 0.302, 0.311), Vector3(0.090, 0.106, 0.045), "#a28d4f"]}
static var faits := {}   # nom : [paupieres baissees, yeux rieurs]
var baisse: MeshInstance3D; var rieur: MeshInstance3D; var t := 0.0; var clin := 0.0; var rire := 0.0
static func poser(corps: Node3D, nom: String) -> Visage: # rend null si ce personnage n'a pas de paupieres
	var q: Array = AUTRES.get(nom, TOUS + [PEAUX[nom]] if PEAUX.has(nom) else []); var tete := corps.get_node_or_null(str(q[0])) as Node3D if not q.is_empty() else null
	if tete == null: return null
	if not faits.has(nom): faits[nom] = [_piece(q, -1.0), _piece(q, 1.0)]
	var v := Visage.new(); v.baisse = _mettre(tete, faits[nom][0]); v.rieur = _mettre(tete, faits[nom][1]); v.t = randf_range(0.6, 4.0); corps.add_child(v); return v
static func _mettre(tete: Node3D, me: Mesh) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = me; m.material_override = Modele.mat(0.0, 0.0, 0.0); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visible = false; tete.add_child(m); return m
static func _piece(q: Array, sens: float) -> ArrayMesh: # sens -1 : ferme, le trait pend ; 1 : il rit, le trait monte
	var o: Vector3 = q[1]; var r: Vector3 = q[2] * Vector3(1.14, 1.08, 1.0) + Vector3(0, 0, 0.030); var peau := Color(str(q[3])).srgb_to_linear(); var encre := Color("#2a1622").srgb_to_linear()
	var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
	for x: float in [-1.0, 1.0]:
		var ici := Vector3(o.x * x, o.y, o.z); var b := v.size()
		for i in 9: for k in 17: var a := i / 8.0 * PI; var e := k / 16.0 * PI; var d := Vector3(cos(e) * sin(a), cos(a), sin(e) * sin(a)); v.append(ici + d * r); n.append((d / r).normalized()); c.append(peau)   # la moitie de devant d'un oeuf
		for i in 8: for k in 16: var p := b + i * 17 + k; ix.append_array([p, p + 17, p + 1, p + 1, p + 17, p + 18])
		b = v.size()
		for i in 13:
			var u := i / 6.0 - 1.0; var y := (-0.10 - 0.34 * (1.0 - u * u)) if sens < 0.0 else (-0.32 + 0.80 * (1.0 - u * u)); var z := sqrt(maxf(0.0, 1.0 - u * u * 0.72 - y * y)); var g := 0.17 * (1.0 - 0.55 * u * u)
			for k in 6: var e := k / 6.0 * TAU; v.append(ici + Vector3(u * 0.85, y + sin(e) * g, z) * r + Vector3(0, 0, cos(e) * g * r.y)); n.append(Vector3(0, sin(e), cos(e))); c.append(encre)
		for i in 12: for k in 6: var p := b + i * 6 + k; var s := b + i * 6 + (k + 1) % 6; ix.append_array([p, s, p + 6, s, s + 6, p + 6])
	var l := []; l.resize(Mesh.ARRAY_MAX); l[Mesh.ARRAY_VERTEX] = v; l[Mesh.ARRAY_NORMAL] = n; l[Mesh.ARRAY_COLOR] = c; l[Mesh.ARRAY_INDEX] = ix
	var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l); return me
func joie(duree := 1.6) -> void: rire = maxf(rire, duree)
func _process(dt: float) -> void:
	rire -= dt; clin -= dt; t -= dt
	if t <= 0.0: clin = 0.12; t = 0.3 if randf() < 0.18 else randf_range(2.2, 5.5)   # parfois deux fois de suite
	rieur.visible = rire > 0.0; baisse.visible = clin > 0.0 and rire <= 0.0
