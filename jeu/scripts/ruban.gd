class_name Ruban extends MeshInstance3D
# Un souffle : douze metres tout droit ; devant ce qui est lourd il monte de six metres, puis il se penche. Enfant de ce qui souffle, face a +Z.
const LONG := 12.0; const DEMI := 1.2; const EPAIS := 2.4; const MONTE := 6.0; const PENCHE := 4.6; const VITE := 3.0; const ECART := 1.6; const VISEE := 0.6
const DURS := ["porte", "passage", "ronces", "fissure", "murglace", "congere", "portecotes", "cotes", "hersevent", "ecorce", "geant", "mere", "tete", "igloo", "virage"]   # le reste du decor laisse passer le vent
var m; var source: Node3D; var vif := true; var pied := Vector3.ZERO; var dir := Vector3.BACK; var cote := Vector3.RIGHT
var long_max := LONG; var droit := false; var vieux := false; var haut := MONTE; var bute := false; var axe := LONG; var pen := 0.0; var quoi: Object = null; var mur := 99.0; var regard := 0.0; var vu := Vector4.ZERO; var bruit := 0.0; var toise := MONTE; var pen_max := PENCHE; var large := DEMI; var colonne := false; var recul := 0.0
static var forme: ArrayMesh; static var encre: ShaderMaterial
static func creer(monde: Node3D, s: Node3D, c: Color, vise := false) -> Ruban:
	if forme == null: _former(); encre = ShaderMaterial.new(); encre.shader = preload("res://shaders/ruban.gdshader")
	var r := Ruban.new(); r.m = monde; r.source = s; r.mesh = forme; r.material_override = encre; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.set_instance_shader_parameter("couleur", c); r.set_instance_shader_parameter("vise", float(vise)); r.custom_aabb = AABB(Vector3(-2.2, -0.5, -0.5), Vector3(4.4, 16, 30)); return r
static func _former() -> void: # vingt-six plumes ; UV2 : place dans le ruban, COLOR.r : hauteur
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 26:
		var ph := i / 26.0; var la := fposmod(i * 0.618034, 1.0) * 2.0 - 1.0; var hh := fposmod(i * 0.414214, 1.0)
		for k in 4:
			for q: Vector2 in [Vector2(k, -1), Vector2(k + 1, -1), Vector2(k + 1, 1), Vector2(k, -1), Vector2(k + 1, 1), Vector2(k, 1)]: st.set_uv(Vector2(q.x / 4.0 - 0.5, q.y)); st.set_uv2(Vector2(ph, la)); st.set_color(Color(hh, 0, 0)); st.set_normal(Vector3.UP); st.add_vertex(Vector3(la, hh, ph * 12.0))
	forme = st.commit()
func _ready() -> void: if source: add_to_group("rubans"); regard = randf() * 0.12
func tracer(force := false) -> void: # force : la visee regarde a chaque fois
	if source: pied = source.global_position; dir = Vector3(sin(source.global_rotation.y), 0, cos(source.global_rotation.y))
	cote = Vector3.UP.cross(dir); visible = vif; if not vif: return
	if colonne:
		bute = true; axe = 0.0; haut = toise; quoi = null; regard -= get_physics_process_delta_time(); if regard <= 0.0: regard = 0.5; pen = _libre()
		_dessiner(); return
	regard -= get_physics_process_delta_time(); if regard <= 0.0 or force: regard = 0.12; mur = _mur()
	var d := mur; quoi = null
	for o in m.get_tree().get_nodes_in_group("poids"):
		if o == source or not Vent.lourd(o): continue
		var gros: bool = o.id == "galetboudeur"; var v: Vector3 = o.global_position - pied; if v.y < (-2.4 if gros else -0.8) or v.y > 1.6 or absf(v.dot(cote)) > DEMI + (0.7 if gros else 0.0): continue
		var e: float = v.dot(dir) - {"boulet": 1.12, "galetboudeur": 1.2}.get(o.id, 0.59); if gros and v.dot(dir) > -1.2: e = maxf(e, 0.21)
		if e > 0.2 and e < d: d = e; quoi = o
	bute = d <= long_max; axe = maxf(d - ECART, 0.4) if bute else long_max; haut = toise
	if bute and (regard >= 0.119 or force): pen = 0.0 if droit else _libre()
	elif not bute: pen = 0.0
	_dessiner()
func _dessiner() -> void:
	var n := Vector4(axe, haut if bute else 0.0, pen if bute else 0.0, large / DEMI); if not n.is_equal_approx(vu): vu = n; set_instance_shader_parameter("trajet", n)
func _dur(c: Object) -> bool:
	if c == m.terre: return true
	var p: Node = c.get_parent() if c is Node else null; return p is Mecanisme and (p.g in DURS or p.d.get("dur", false))
func _rayon(a: Vector3, b: Vector3) -> float: # distance du premier mur ; les panneaux, les oeufs et les habitants laissent passer
	var sauf: Array[RID] = []; var w: PhysicsDirectSpaceState3D = m.get_world_3d().direct_space_state
	for i in 7:
		var r := w.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1 | 4, sauf)); if r.is_empty(): return 99.0
		if _dur(r.collider): return a.distance_to(r.position)
		sauf.append(r.rid)
	return 99.0
func _mur() -> float:
	var l: Array[float] = []; for s: float in [-0.6, 0.0, 0.6]: var a := pied + Vector3.UP * VISEE + cote * s; l.append(_rayon(a, a + dir * long_max))
	return l[1] if l[1] < 90.0 else (maxf(l[0], l[2]) if maxf(l[0], l[2]) < 90.0 else 99.0)
func _libre() -> float: var a := pied + dir * axe + Vector3.UP * (haut + 0.45); return clampf(_rayon(a, a + dir * (pen_max + 1.1)) - 1.1, 0.0, pen_max)
func ou(p: Vector3, demi := DEMI) -> int: # 0 : dehors ; 1 : a plat ; 2 : dans la montee ; 3 : dans le penchant
	var v := p - pied; if absf(v.dot(cote)) > demi + large - DEMI: return 0
	var s := v.dot(dir)
	if bute:
		if s >= axe - large and s <= axe + fond() and v.y > -0.6 and v.y < haut + 0.9: return 2   # jusqu'au mur : on ne sort pas du vent en poussant vers la paroi
		if s > axe and s <= axe + pen + 0.2 and v.y > haut - 1.3 and v.y < haut + 0.9: return 3
	return 1 if s > -0.2 and s < axe + 0.2 and v.y > -0.7 and v.y < EPAIS else 0
func fond() -> float: return large + recul if colonne else (ECART if quoi else ECART + 1.4)   # la paroi recule un peu en montant
func touche(c: Vector3, r: float) -> bool:
	var v := c - pied; if absf(v.dot(cote)) > large + r * 0.5: return false
	var s := v.dot(dir); var b := r * 0.5
	if bute and absf(s - axe) <= DEMI + b and v.y > -0.3 and v.y < haut + 0.6: return true
	if bute and s > axe and s < axe + pen + b and v.y > haut - 0.6 and v.y < haut + 2.0: return true
	return s > 0.2 and s < axe + (DEMI if bute else 0.0) + b and v.y > -0.5 and v.y - b < EPAIS
func mene(p: Vector3, pas: float, dessous := 0.0) -> Vector3: # ou va une chose legere ; dessous : ce qui depasse au-dessus d'elle (le coussin du nuage)
	var v := p - pied; var s := v.dot(dir); var l := move_toward(v.dot(cote), 0.0, pas * 0.6); var y := v.y; var h := haut - dessous
	if not bute: s = move_toward(s, axe, pas)
	elif y >= h - 0.01: s = move_toward(s, axe + pen, pas); y = move_toward(y, h, pas * 0.3)
	elif s > axe - 0.25: s = move_toward(s, axe, pas); y = minf(h, y + pas)
	else: s = move_toward(s, axe, pas)
	return pied + dir * s + cote * l + Vector3.UP * y
