class_name Tonnerre extends Node3D
# Le battement du plateau : toutes les trois secondes, les totems lancent leur eclair et les menhirs font un pas.
# L'eclair va droit. Le miroir le tourne. La pierre d'orage le garde. Tout le reste l'arrete.
const TEMPS := 3.2; const PORTEE := 45.0; const HAUT := 0.62; const REBONDS := 8
var m; var t := 0.0; var coups := 0; var pointille: MeshInstance3D; var coup: MeshInstance3D; var vue := 0.0; var lueur := 0.0; var mat: StandardMaterial3D; var chemins: Array = []
static func de(monde: Node3D) -> Tonnerre: # un seul par terre, cree quand on en a besoin
	for x in monde.get_children(): if x is Tonnerre: return x
	var o := Tonnerre.new(); o.m = monde; monde.add_child(o); return o
func _ready() -> void:
	pointille = _encre(Color("#ffb52e")); coup = _encre(Color("#fff6c8")); mat = coup.material_override
func _encre(c: Color) -> MeshInstance3D:
	var o := MeshInstance3D.new(); var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = c; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; o.material_override = mt; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); return o
func _physics_process(dt: float) -> void:
	t += dt; vue -= dt; lueur = maxf(0.0, lueur - dt)
	mat.albedo_color.a = smoothstep(0.0, 0.35, lueur)   # il s'eteint en douceur, sans clignoter
	if vue <= 0.0: vue = 0.12; _tracer()
	if t >= TEMPS: t -= TEMPS; _frapper()
func suivre(depart: Vector3, dir: Vector3, sauf: Array[RID]) -> Dictionary: # le chemin d'un eclair, et ce qu'il touche au bout
	var pts: Array = [depart]; var reste := PORTEE; var espace := get_world_3d().direct_space_state; var saute := sauf.duplicate(); var p := depart; var a := dir
	for i in REBONDS + 1:
		var q := PhysicsRayQueryParameters3D.create(p, p + a * reste, 1 | 2 | 4, saute); var r := espace.intersect_ray(q)
		if not r: pts.append(p + a * reste); return {"pts": pts, "bout": null, "dir": a}
		var c: Object = r.collider
		if c is Node and c.has_meta("laisse"): saute.append(r.rid); continue   # un Porteur en place laisse passer l'eclair
		if not (c is ObjetPlateau and c.id == "miroir" and not c.mort): pts.append(r.position); return {"pts": pts, "bout": c, "dir": a}
		var centre := Vector3(c.global_position.x, p.y, c.global_position.z); reste -= p.distance_to(centre); pts.append(centre); var b: Vector3 = c.renvoi(a)
		if b == Vector3.ZERO or reste <= 0.5: return {"pts": pts, "bout": c, "dir": a}
		saute = [c.get_rid()] as Array[RID]; p = centre; a = b
	return {"pts": pts, "bout": null, "dir": a}
func _tracer() -> void: # le chemin a venir, en pointilles
	chemins = []; for x in get_tree().get_nodes_in_group("totems"): if x.m == m and x.vif(): chemins.append(suivre(x.global_position + Vector3.UP * HAUT, x.global_basis.z, [x.coll.get_rid()] as Array[RID]))
	if chemins.is_empty(): pointille.mesh = null; return
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c in chemins:
		for i in c.pts.size() - 1:
			var a: Vector3 = c.pts[i]; var u: Vector3 = c.pts[i + 1] - a; var l := u.length(); if l < 0.1: continue
			u /= l; var s := fmod(t * 1.5, 0.8); while s < l: _barre(st, a + u * s, a + u * minf(s + 0.4, l), 0.045); s += 0.8
	pointille.mesh = st.commit()
func _barre(st: SurfaceTool, a: Vector3, b: Vector3, r: float) -> void: # deux lames croisees : ca se voit de partout
	var u := (b - a).normalized(); var x := u.cross(Vector3.UP) if absf(u.y) < 0.9 else Vector3.RIGHT; x = x.normalized() * r; var y := u.cross(x).normalized() * r
	for w: Vector3 in [x, y]: for q: Vector3 in [a - w, b - w, b + w, a - w, b + w, a + w]: st.add_vertex(q)
func _frapper() -> void:
	coups += 1; _tracer(); var h: Heros = m.heros; var marcheurs := false
	for x in get_tree().get_nodes_in_group("menhirs"): if x.m == m: x.pas_a_faire = true; marcheurs = true
	if chemins.is_empty():
		if marcheurs: Sons.jouer("tonnerre", h.global_position, 0.45)
		return
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var g := RandomNumberGenerator.new(); g.seed = coups; var pres := 99.0
	for c in chemins:
		for i in c.pts.size() - 1:
			var a: Vector3 = c.pts[i]; var b: Vector3 = c.pts[i + 1]; var n := maxi(1, int(a.distance_to(b) / 0.7)); var p := a
			for k in range(1, n + 1):
				var q := a.lerp(b, float(k) / n)
				if k < n: q += Vector3(g.randf_range(-1, 1), g.randf_range(-1, 1), g.randf_range(-1, 1)) * 0.2
				_barre(st, p, q, 0.10); p = q
			pres = minf(pres, h.global_position.distance_to(Geometry3D.get_closest_point_to_segment(h.global_position, a, b)))
		_toucher(c)
	coup.mesh = st.commit(); lueur = 0.45; if pres < 30.0: Sons.jouer("eclair", h.global_position, 0.7 * (1.0 - pres / 32.0))
	Sons.jouer("tonnerre", h.global_position, 0.55 if pres < 30.0 else 0.22)
func _toucher(c: Dictionary) -> void:
	var o: Object = c.bout; if o == null or not is_instance_valid(o): return
	m.eclaboussure(c.pts[-1], Color("#fff3b0"), 8)
	if o is Heros: # ni flamme perdue ni chute : les cheveux dresses, et un pas en arriere
		if not o.bloque: o.velocity += c.dir * 5.0 + Vector3.UP * 2.5; Sons.jouer("gresille", o.global_position); m.astuce("cheveux", "Bzzt ! Les cheveux d'Ougo tiennent debout tout seuls.")
	elif o is ObjetPlateau: o.foudre()
	elif o is Node and o.get_parent() is MecaPlateau: o.get_parent().foudre()
