class_name ObjetToundra extends Objet
# Les trois empreintes de la Toundra : le glacon qui glisse, le traineau qui devale, la chouette qui emporte.
const FILE := 6.5      # vitesse du glacon sur la glace
const SEUIL := 6.5     # vitesse a laquelle le traineau creve une congere
const VITE := 15.0     # le traineau ne va jamais plus vite
const PORTEE := 11.0; const HAUT := 4.6   # le vol de la chouette
const HAUTEURS := {"feu": 0.5, "champilampe": 1.2, "graine": 0.4, "grenouille": 0.85, "scarabee": 0.9, "tambour": 0.65, "rondin": 0.8, "traineau": 0.5, "grillon": 0.55, "coquille": 1.05}
var sens := Vector3.ZERO; var fonte := 0.0; var plaque := false; var bruit := 0.0          # glacon
var pilote := false; var cap := 0.0; var arret := 0.0; var repos := false; var appui := 0.0; var haut_n := Vector3.UP; var air := 0.0; var montee := 0.0; var saute := 0.0   # traineau
var etat := "guette"; var charge: Node3D; var y0 := 0.0; var parcouru := 0.0                 # chouette

func _ready() -> void:
	super(); cap = rotation.y
	if id == "glacon": forme.shape = biseau(); forme.position.y = 0.0
	if id == "chouette": y0 = global_position.y; global_position.y += 1.25
func _physics_process(dt: float) -> void:
	bruit = maxf(0.0, bruit - dt)
	if id == "chouette": _chouette(dt); return
	if mort or (is_instance_valid(porteur) and porteur): return
	if enfoui > 0.0: return
	if leger(): t += dt; _planer(dt); return
	if id == "glacon": _glacon(dt)
	elif pilote: _devaler(dt)
	else: super(dt); if id == "traineau": _attendre(dt)

# ------------------------------------------------------------ le glacon
static var taille: ConvexPolygonShape3D
static func biseau() -> ConvexPolygonShape3D: # un cube au pied taille en biais : il passe les petits rebords sans buter
	if taille == null:
		var l := PackedVector3Array(); for y: Array in [[0.0, 0.46], [0.15, 0.59], [1.2, 0.59]]: for a in 4: l.append(Vector3(y[1] if a % 2 else -y[1], y[0], y[1] if a > 1 else -y[1]))
		taille = ConvexPolygonShape3D.new(); taille.points = l
	return taille
func _fond() -> float: return m.hauteur(global_position.x, global_position.z)
func _glacon(dt: float) -> void:
	if m.lave and _brule(dt): return
	_fondre(dt)
	if mort: return
	if plaque: _flotter(dt); return
	if global_position.y < m.eau + 0.02 and not m.nues and _fond() < m.eau - 0.5: _plaquer(); return
	if lance != Vector3.ZERO or (is_instance_valid(lie) and lie and not lie.inverse): vit = 0.0
	if vit <= 0.0: super._physics_process(dt); return
	t += dt; var glace: bool = m.sur_glace(global_position); vit = FILE if glace and vit > 1.5 else move_toward(vit, 0.0, 12.0 * dt)
	var v0 := vit; velocity = Vector3(sens.x * vit, maxf(velocity.y - 22.0 * dt, -20.0), sens.z * vit); move_and_slide()
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if absf(c.get_normal().y) < 0.5 and c.get_normal().dot(sens) < -0.5: _choc(c.get_collider(), v0); break
	if vit > 3.0:
		for b in get_tree().get_nodes_in_group("ennemis"): if b.global_position.distance_to(global_position + Vector3.UP * 0.4) < 1.25: b.toucher(2, global_position)
		if bruit <= 0.0: bruit = 0.5; Sons.jouer("glisse", global_position, 0.6)
	for v in get_tree().get_nodes_in_group("virage"): _tourner(v)
func pousser(n: Vector3) -> void: # n : la face touchee par Ougo ; il part dans l'axe de cette face
	if plaque or mort or vit > 2.6 or (is_instance_valid(lie) and lie): return
	var mieux := -2.0
	for k in 4: var q := avant().rotated(Vector3.UP, k * PI / 2.0); if q.dot(-n) > mieux: mieux = q.dot(-n); sens = q
	for v in get_tree().get_nodes_in_group("virage"): # colle au mur courbe, il ne part que vers lui : sinon on viserait droit derriere, sans s'en servir
		var e: Vector3 = (global_position - v.global_position) * Vector3(1, 0, 1)
		if e.length() < 3.3 and e.normalized().dot(sens) > 0.7 and v.invite() != "":
			if bruit <= 0.0: bruit = 1.5; Sons.jouer("non", global_position); m.hud.toast("Si près du mur courbe, il ne prend pas d'élan. Lance-le de plus loin, vers le mur.")
			return
		var av := e.dot(sens); var s2: Vector3 = v.sortie(sens)
		if e.length() < 1.9 and ((s2 == Vector3.ZERO and av < 0.0) or (s2 != Vector3.ZERO and av < 0.9 and (e - sens * av).dot(s2) <= -1.0)): return   # il bute deja : inutile d'insister
	if m.sur_glace(global_position): vit = FILE
	else: vit = maxf(vit, 2.3)
func _choc(k: Object, v: float) -> void:
	var p: Object = k.get_parent() if k is StaticBody3D else k
	if v > 3.0: Sons.jouer("choc_glace", global_position); m.eclaboussure(global_position + sens * 0.6 + Vector3.UP * 0.5, Color("#dff8ff"), 6)
	if p.has_method("choc"): p.choc(self)
	if k is ObjetToundra and k.id == "glacon" and not k.plaque and v > 3.0: k.sens = sens; k.vit = v   # l'elan passe d'un glacon a l'autre
	vit = 0.0
func _tourner(v: Node3D) -> void: # un mur de glace courbe devie le glacon
	var e: Vector3 = global_position - v.global_position; e.y = 0.0
	if vit < 1.0 or e.length() > 1.75: return
	var s2: Vector3 = v.sortie(sens); var av := e.dot(sens); var cote := (e - sens * av).dot(s2)   # mesure en travers de sa course, meme lance un peu de biais
	if s2 == Vector3.ZERO or cote <= -1.0: # de dos, ou mal vise : il bute
		if av < 0.0: _choc(v, vit)
	elif cote >= 1.0: # trop loin du creux : la glace l'attend au fond
		if av > 0.0: _choc(v, vit)
	elif absf(av) < 0.16:
		var p0 := global_position; global_position = Vector3(v.global_position.x, p0.y, v.global_position.z) + s2 * 0.17; sens = s2; corps.position = global_basis.inverse() * (p0 - global_position); create_tween().tween_property(corps, "position", Vector3.ZERO, 0.18); Sons.jouer("glisse", global_position, 1.0, 1.3); m.eclaboussure(global_position, Color("#dff8ff"), 6)
func _fondre(dt: float) -> void: # pres d'un feu, il fond
	var chaud := false
	for f in get_tree().get_nodes_in_group("chaud"): if f.global_position.distance_to(global_position) < 1.9: chaud = true
	fonte = fonte + dt * (0.45 if m.lave else 1.0) if chaud else maxf(0.0, fonte - dt * 0.5)
	if fonte > 0.0: corps.scale = Vector3.ONE * (1.0 - 0.28 * fonte); if chaud and bruit <= 0.0: bruit = 0.6; Sons.jouer("fonte", global_position, 0.6); m.eclaboussure(global_position, Color("#7fd4ff"), 4)
	if fonte > 2.4: m.eclaboussure(global_position, Color("#7fd4ff"), 12); m.heros.copies.erase(self); effacer()
func _plaquer() -> void: # sur l'eau : une rondelle de glace, large et stable
	plaque = true; vit = 0.0; velocity = Vector3.ZERO; lance = Vector3.ZERO; remove_from_group("poids"); corps.get_node("cube").visible = false; corps.get_node("plaque").visible = true; Modele.pop(corps); forme.shape = Mecanisme.cylindre(1.46, 0.3); forme.position.y = 0.15; collision_mask = 1
	m.plouf(global_position, 0.7); global_position.y = m.eau - 0.5
func _flotter(dt: float) -> void:
	t += dt; var but := Vector3.ZERO
	if is_instance_valid(lie) and lie and not lie.inverse: but = ((lie.global_position + lie.ecart - global_position) * Vector3(1, 0, 1) * 6.0).limit_length(5.0)
	velocity = velocity.move_toward(but, 14.0 * dt); if velocity.length() > 0.05: move_and_slide()
	global_position.y = lerpf(global_position.y, maxf(m.eau - 0.17 + sin(t * 1.5) * 0.015, _fond() + 0.02), minf(1.0, dt * 9.0))   # a maree basse, il se pose sur la vase

# ------------------------------------------------------------ le traineau
func tient() -> bool: return pilote
func siege() -> Vector3: return global_position + haut_n * 0.16 - Vector3(sin(cap), 0, cos(cap)) * 0.25
func _a_bord(h: Heros) -> bool: var v := (h.global_position - global_position).rotated(Vector3.UP, -rotation.y); return h.au_sol and h.monture == null and absf(v.y - 0.42) < 0.35 and absf(v.x) < 0.8 and absf(v.z) < 1.35
func _attendre(dt: float) -> void: # Ougo monte dessus : il part
	var h: Heros = m.heros
	if not _a_bord(h):
		attente = 0.0; repos = false; var v := (h.global_position - global_position).rotated(Vector3.UP, -rotation.y); var vers := Vector2(global_position.x - h.global_position.x, global_position.z - h.global_position.z).normalized()
		if h.au_sol and h.monture == null and not h.bloque and absf(v.y) < 0.6 and absf(v.x) < 1.0 and absf(v.z) < 1.55 and h.e.dir.length() > 0.3 and h.e.dir.normalized().dot(vers) > 0.7 and not h.barre(global_position): appui += dt   # il pousse contre le traineau : il l'enjambe
		else: appui = 0.0
		if appui > 0.2 and global_position.y + 0.42 > _fond() - 0.1: appui = 0.0; h.global_position = global_position + Vector3.UP * 0.42; h.velocity = Vector3.ZERO; repos = false
		return
	attente += dt
	if attente > 0.3 and not repos and m.mare_sous(global_position) == null and not h.bloque and not (is_instance_valid(lie) and lie): _partir(h)
func _partir(h: Heros) -> void:
	pilote = true; cap = rotation.y; vit = 3.6; arret = 0.0; air = 0.0; montee = 0.0; saute = 0.0; velocity = Vector3.ZERO; collision_layer = 0; collision_mask = 1 | 4 | 16; floor_snap_length = 0.45; floor_max_angle = deg_to_rad(55); var s := SphereShape3D.new(); s.radius = 0.45; forme.shape = s; forme.position.y = 0.45; h.monter(self); Sons.jouer("traineau", global_position)
func _garer() -> void: # Ougo est descendu, ou a saute
	pilote = false; repos = true; attente = 0.0; vit = 0.0; collision_layer = 4; collision_mask = 1 | 4 | 2; forme.shape = Mecanisme.boite(info.boite); forme.position.y = info.h; rotation.y = cap; corps.rotation = Vector3.ZERO; floor_snap_length = 0.1
func _descendre_ici() -> void: var h: Heros = m.heros; _garer(); if h.monture == self: h.monture = null; h.corps.rotation.x = 0.0; h.global_position = global_position + Vector3.UP * 0.5; h.velocity = Vector3.ZERO
func _devaler(dt: float) -> void:
	t += dt; var h: Heros = m.heros
	if h.monture != self: var v := velocity; _garer(); velocity = v; return
	var c := KinematicCollision3D.new(); var sol := is_on_floor(); var n := get_floor_normal() if sol else Vector3.UP
	var colle: bool = sol and saute <= 0.0 and m.colle(global_position); saute = maxf(0.0, saute - dt); floor_snap_length = 1.3 if colle else 0.45 if saute <= 0.0 else 0.0
	if not sol and saute <= 0.0 and test_move(global_transform, Vector3.DOWN * 0.16, c) and c.get_normal().y > 0.6: sol = true; n = c.get_normal()
	var d := h.e.dir.limit_length(1.0) if not h.bloque else Vector2.ZERO; var frein := 0.0
	if d.length() > 0.2: # on penche vers ou l'on veut aller ; en arriere, on freine
		var ecart := wrapf(atan2(d.x, d.y) - cap, -PI, PI)
		if absf(ecart) > 2.3: frein = 10.0
		else: cap += clampf(ecart * 1.6, -1.0, 1.0) * (1.9 if sol else 0.5) * dt
	var a := Vector3(sin(cap), 0, cos(cap)); var v0 := vit; var pente := (a - n * a.dot(n)).normalized().y * vit if sol else 0.0
	if sol and not colle and saute <= 0.0 and vit > 5.0 and montee - pente > 1.2: saute = 0.22; velocity = Vector3(a.x * vit, montee, a.z * vit); sol = false; floor_snap_length = 0.0   # le sol se derobe : il decolle avec son elan
	montee = pente if sol else 0.0
	if sol:
		if air > 0.35 and m.d.has("croisiere"): vit = clampf(maxf(vit, velocity.dot((a - n * a.dot(n)).normalized()) * 0.95), 0.0, m.d.vite)   # il retombe dans la pente : sa chute devient de la vitesse
		if air > 0.35: Sons.jouer("pouf", global_position, 0.8); m.eclaboussure(global_position, Color("#eef4ff"), 12); m.secousse(0.15)
		air = 0.0; var glace: bool = m.sur_glace(global_position); vit += Heros.G * 0.9 * (n.x * a.x + n.z * a.z) * dt; vit = clampf(move_toward(vit, 0.0, ((0.25 if glace else 1.5) + frein + maxf(0.0, vit - m.d.get("croisiere", 99.0)) * m.d.get("frein", 0.0) + (45.0 if m.mare_sous(global_position) else 0.0)) * dt), 0.0, m.d.get("vite", VITE)); v0 = vit
		velocity = (a - n * a.dot(n)).normalized() * vit + Vector3.DOWN * 0.6
	else: air += dt; velocity = Vector3(a.x * vit, maxf(velocity.y - 13.0 * dt, -20.0), a.z * vit)
	var p0 := global_position; move_and_slide()
	for i in get_slide_collision_count():
		var k := get_slide_collision(i); var nk := k.get_normal(); var de := nk.dot(a)
		if nk.y > 0.55 or de > -0.05: continue
		var p: Object = k.get_collider().get_parent() if k.get_collider() is StaticBody3D else k.get_collider()
		if p.has_method("creve"):
			if p.creve(v0): global_position = p0 + a * v0 * dt; vit = v0 * 0.92
			else: vit = 0.0
		elif de < -0.72: # de plein fouet
			if v0 > 4.0: Sons.jouer("coup", global_position); m.secousse(0.35); m.eclaboussure(global_position + a * 0.6 + Vector3.UP * 0.4, Color("#eef4ff"), 12)
			if p.has_method("choc"): p.choc(self)
			var vp: float = m.vers_piste(); vit = v0 * 0.55 if vp < INF and v0 > 4.0 else 0.0   # sur la longue piste, il rebondit et repart dans le bon sens
			if vit > 0.0: cap = vp + PI; global_position += nk * 0.1
		else: var g := (a - nk * de); g.y = 0.0; cap = lerp_angle(cap, atan2(g.x, g.z), minf(1.0, dt * 14.0)); vit *= 1.0 - 0.6 * dt   # il frotte le bord et le suit
		break
	for b in get_tree().get_nodes_in_group("ennemis"): if vit > 3.0 and b.global_position.distance_to(global_position) < 1.5: b.toucher(2, global_position)
	# posture : le traineau epouse la pente
	haut_n = haut_n.lerp(n if sol else Vector3(-a.x * velocity.y, maxf(vit, 4.0) * 1.6, -a.z * velocity.y).normalized(), 1.0 - exp(-10.0 * dt)).normalized(); rotation.y = cap; var r := Vector3(cos(cap), 0, -sin(cap)); corps.rotation = Vector3(asin(clampf(haut_n.dot(a), -0.9, 0.9)), 0.0, -asin(clampf(haut_n.dot(r), -0.9, 0.9)))
	h.porte = 0.2; h.global_position = siege()
	if sol and vit > 2.5: brule += dt * vit; if brule > 1.6: brule = 0.0; m.eclaboussure(global_position - a * 1.0, Color("#eef4ff"), 4); if bruit <= 0.0: bruit = 0.45; Sons.jouer("glisse", global_position, clampf(vit / 15.0, 0.25, 0.9), 0.7 + vit / 25.0)
	if global_position.y < m.eau - 0.2 and _fond() < m.eau - 0.4: h.monture = null; h.copies.erase(self); h.global_position = global_position; h.corps.rotation.x = 0.0; h.velocity = Vector3.ZERO; pilote = false; effacer(); return
	if global_position.y < _fond() - 4.0: # monte a cheval sur une paroi, il est passe sous le sol : Ougo revient a sa derniere place sure
		h.monture = null; h.copies.erase(self); h.global_position = h.sur + Vector3.UP * 0.1; h.corps.rotation.x = 0.0; h.velocity = Vector3.ZERO; pilote = false; effacer(); return
	arret = arret + dt if vit < 0.4 and sol else 0.0
	if arret > 0.45: _descendre_ici()

# ------------------------------------------------------------ la chouette
static func depose(monde: Node3D, p: Vector3, a: Vector3) -> Vector3: # ou tombe ce qu'emporte une chouette peinte en p
	var q := p + Vector3.UP * (1.25 + HAUT - 1.2); var loin := PORTEE
	for i in 23: if monde.brulant(p + a * (i * 0.5 + 1.2)): loin = i * 0.5; break   # elle ne survole pas la lave
	var fin := q + a * loin; var e := monde.get_world_3d().direct_space_state; var r := e.intersect_ray(PhysicsRayQueryParameters3D.create(q, fin + a * 1.2, 1))
	if r: fin = r.position - a * 1.3
	r = e.intersect_ray(PhysicsRayQueryParameters3D.create(fin, fin + Vector3.DOWN * 30.0, 1 | 4)); return Vector3(fin.x, maxf(r.position.y if r else -30.0, monde.eau), fin.z)
func _sous(o: Objet) -> bool: # une chose posee juste sous elle
	if o == self or o.mort or o.id in ["boulet", "luciole", "ptero", "chouette", "os"] or (o.id == "graine" and o.pousse > 0.0) or (is_instance_valid(o.lie) and o.lie) or o.lance != Vector3.ZERO or o.tient(): return false
	var v := o.global_position - global_position; if Vector2(v.x, v.z).length() > 1.3 or v.y > -0.3 or v.y < -2.7: return false
	var h: Vector3 = m.heros.global_position - o.global_position; return not (m.heros.au_sol and Vector2(h.x, h.z).length() < 1.2 and h.y > 0.25)   # Ougo dessus : trop lourd
func _chouette(dt: float) -> void:
	t += dt; if mort: return
	var h: Heros = m.heros; var a := avant(); var bat := 9.0 if etat in ["guette", "vole"] else 15.0
	corps.get_node("aileG").rotation.z = sin(t * bat) * 0.55; corps.get_node("aileD").rotation.z = -sin(t * bat) * 0.55; corps.get_node("tete").rotation.y = sin(t * 1.3) * 0.5 if etat == "guette" else 0.0; corps.rotation.x = lerpf(corps.rotation.x, 0.45 if etat == "vole" else 0.0, dt * 6.0)
	if charge and not is_instance_valid(charge) or (charge is Objet and charge.mort) or (charge == h and (h.lie != self or not h.inverse)): charge = null; if etat != "part": _part()
	match etat:
		"guette":
			global_position.y = lerpf(global_position.y, y0 + 1.25 + sin(t * 2.4) * 0.08, dt * 5.0); attente += dt
			if h.lie == self and h.inverse: _emporte(h)
			elif attente > 0.5: for o in get_tree().get_nodes_in_group("liable"): if o is Objet and _sous(o): o.porteur = self; o.velocity = Vector3.ZERO; _emporte(o); break
		"monte": global_position.y += 3.4 * dt; if global_position.y >= y0 + 1.25 + HAUT: etat = "vole"
		"vole":
			var q := global_position + Vector3.DOWN * 1.2; var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(q, q + a * 1.3, 17 if m.nues and charge is ObjetFalaises else 1))   # les orteils de l'Eventine s'accrochent aux filets
			if r or parcouru >= PORTEE: _part()
			elif m.brulant(global_position + a * 1.2): _part(); m.astuce("chouette", "La lave roussit ses plumes : la chouette ne va pas plus loin.")
			else: global_position += a * 4.8 * dt; parcouru += 4.8 * dt
		"part": global_position += (a * 4.0 + Vector3.UP * 5.0) * dt; reste_vol -= dt; if reste_vol <= 0.0: h.copies.erase(self); effacer()
	if charge is Objet: var but: Vector3 = global_position + Vector3.DOWN * (0.42 + HAUTEURS.get(charge.id, 1.22)); charge.global_position = charge.global_position.lerp(but, 1.0 - exp(-12.0 * dt))
	elif charge == h: h.porte = 0.2
var reste_vol := 1.1
func _emporte(o: Node3D) -> void: charge = o; etat = "monte"; parcouru = 0.0; Sons.jouer("chouette", global_position)
func _part() -> void:
	if etat == "part": return
	etat = "part"; if charge is Objet: charge.porteur = null; charge.velocity = Vector3.ZERO
	elif charge == m.heros: m.heros.lacher(); m.heros.velocity = Vector3.ZERO
	charge = null; remove_from_group("liable"); Sons.jouer("chouette", global_position, 0.6, 1.2)
func effacer() -> void:
	if is_instance_valid(charge) and charge is Objet: charge.porteur = null
	charge = null
	if pilote and not mort: _descendre_ici()
	super()
