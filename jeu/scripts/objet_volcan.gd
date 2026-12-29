class_name ObjetVolcan extends Objet
# Les trois empreintes du Volcan : la tortue de basalte, le piment boum, le geyser.
const PAS := 2.4; const FLAIR := 22.0                      # la tortue : sa marche, son nez
const TIEDE := 1.9; const RAYON := 2.6; const MECHE := 2.0   # le piment : portee d'une flamme, portee du boum, temps pour s'ecarter
const REPOS := 2.4; const CYCLE := 6.0; const HAUTE := 3.6   # le geyser : repos 2,4 s, montee 1,2, tenue 1,6, descente 0,8
const DESSUS := {"bloc": 1.2, "glacon": 1.2, "tortue": 0.6, "tambour": 0.62, "feu": 0.35, "piment": 0.62, "graine": 0.36, "champilampe": 1.0, "grenouille": 0.8, "scarabee": 0.86, "rondin": 0.82, "traineau": 0.34, "grillon": 0.5}
var etat := "dort"; var chaude := 0.0; var appat: Node3D; var cap := 0.0; var vy := 0.0; var cote := 1.0; var marche := 0.0; var nage := false; var arrete := 0.0; var repue := 0.0   # tortue
var chauffe := 0.0; var meche := 0.0; var fin := -1.0      # piment
var passager: Objet; var leve := 0.0; var nuages: Vapeur; var chatouille := 0.0   # geyser

func _ready() -> void:
	super(); cap = rotation.y
	match id:
		"tortue":
			forme.shape = Mecanisme.cylindre(1.05, 0.6); remove_from_group("liable"); add_to_group("tortues"); rotation.y = 0.0; corps.rotation.y = cap; collision_mask = 1 | 4   # le corps ne tourne jamais : seul le dessin tourne
			for n in corps.get_children(): n.set_meta("p", n.position)
		"piment": remove_from_group("poids"); add_to_group("piments"); if copie: add_to_group("appats")
		"geyser":
			forme.shape = Mecanisme.cylindre(0.65, 0.22); remove_from_group("liable"); remove_from_group("poids"); add_to_group("geysers"); corps.get_node("jet").visible = false; t = 0.0; nuages = Vapeur.creer(14); add_child(nuages); nuages.position.y = 0.2; collision_mask = 0
func _physics_process(dt: float) -> void:
	if mort: return
	if leger(): t += dt; _planer(dt); return
	match id:
		"tortue": _tortue(dt)
		"piment": _piment(dt); if not mort: super(dt)
		"geyser": _geyser(dt)
		_: super(dt)
static func plat(v: Vector3) -> float: return Vector2(v.x, v.z).length()
func mou() -> bool: return id == "tortue" or super()

# ------------------------------------------------------------ la tortue : elle dort, sauf si ca sent bon
func dessus(p: Vector3) -> bool: var v := p - global_position; return absf(v.y - 0.6) < 0.4 and plat(v) < 1.35
func _sent() -> Node3D: # le piment le plus proche, sauf sur son dos ; elle garde son idee tant qu'un autre n'est pas nettement plus pres
	var mieux: Node3D = null; var r := FLAIR
	for o in get_tree().get_nodes_in_group("appats"):
		var v: Vector3 = o.global_position - global_position; var l := plat(v)
		if not o.sent_bon() or (repue > 0.0 and o is Mecanisme) or absf(v.y) > 6.0 or (l < 1.3 and v.y > 0.3 and v.y < 2.0): continue
		l -= 0.5 if o == appat else 0.0; if l < r: r = l; mieux = o
	return mieux
func _tortue(dt: float) -> void:
	t += dt; repue = maxf(0.0, repue - dt); var h: Heros = m.heros; var brulait := chaude > 0.0; chaude = maxf(0.0, chaude - dt); if brulait and chaude <= 0.0: _tiedir(false)
	var l := _charge(0.6, 1.25); appat = _sent(); var v := Vector3.ZERO; var vise := Vector3.ZERO
	if appat: vise = appat.global_position - global_position
	if enfoui > 0.0 and (enfoui < PROF or not sable.danse): _posture(dt, 0.0, vise); return   # prise dans le sable
	match etat:
		"dort": if appat: etat = "baille"; attente = 1.2; Sons.jouer("tortue", global_position)
		"baille":
			attente -= dt
			if appat == null: etat = "dort"
			elif attente <= 0.0: etat = "marche"
		"marche":
			if appat == null: etat = "dort"
			elif plat(vise) < 1.7 and absf(vise.y) < 1.0: etat = "mange"; attente = 0.6; Sons.jouer("miam", global_position); appat.manger()
			elif plat(vise) > 0.15: v = Vector3(vise.x, 0, vise.z).normalized() * minf(PAS, plat(vise) / dt)
		"mange":
			attente -= dt; if attente <= 0.0: etat = "dort"; chaude = 8.0; repue = 14.0; _tiedir(true)
	var p0 := global_position; var dep := _avancer(v, dt, l) if v != Vector3.ZERO else Vector3.ZERO
	arrete = arrete + dt if v != Vector3.ZERO and dep.length() < 0.2 * PAS * dt else 0.0
	if not (is_instance_valid(porteur) and porteur): # dans un jet de vapeur, c'est le geyser qui decide de sa hauteur
		var y := _appui(dep.normalized(), l)
		if y > p0.y - 0.03: vy = 0.0; dep.y = minf(y - p0.y, 2.6 * dt) if y > p0.y else (y - p0.y) * minf(1.0, dt * 9.0)
		else: vy = maxf(vy - 22.0 * dt, -20.0); dep.y = maxf(vy * dt, y - p0.y)
	global_position = p0 + dep
	for c in l: if c != h and not c.is_on_floor(): c.global_position += dep   # Ougo et ce qui est pose dessus sont deja portes par move_and_slide
	if dep.length() > 0.3 * PAS * dt and h in l: h.porte = 0.2
	if not m.lave and global_position.y < m.eau - 1.3 and m.hauteur(p0.x, p0.z) < m.eau - 0.5: m.plouf(global_position); h.copies.erase(self); effacer(); return   # dans l'eau, le basalte coule
	_posture(dt, Vector2(dep.x, dep.z).length() / dt, vise)
func _avancer(v: Vector3, dt: float, l: Array) -> Vector3: # tout droit ; devant un obstacle, elle le longe
	var sauf: Array[RID] = [m.terre.get_rid()]; for c in l: sauf.append(c.get_rid())
	for k: float in [0.0, 0.26, -0.26, 0.52, -0.52, 0.79, -0.79, 1.05, -1.05, 1.31, -1.31]:
		var a := v.rotated(Vector3.UP, k * cote); var dep := a * cos(k) * dt; var u := a.normalized(); var bas: float = global_position.y + (0.95 if nage else 0.75); var ok := true
		for s: float in [0.0, 0.55, -0.55]: var q := global_position + dep + u.rotated(Vector3.UP, s) * 1.05; if m.hauteur(q.x, q.z) > bas: ok = false; break
		if not ok: continue
		var e := PhysicsTestMotionParameters3D.new(); e.from = global_transform.translated(Vector3.UP * 0.30); e.motion = dep; e.exclude_bodies = sauf
		if enfoui <= 0.0 and PhysicsServer3D.body_test_motion(get_rid(), e): continue   # sous le sable, rien ne la gene
		if k < 0.0: cote = -cote
		return dep
	return Vector3.ZERO
func _appui(a: Vector3, l: Array) -> float: # ce qui la porte : la lave, le sol ou une chose
	nage = m.brulant(global_position); var y: float = m.eau - 0.15 + sin(t * 1.5) * 0.012 if nage else -99.0; var sauf: Array[RID] = [get_rid()]; for c in l: sauf.append(c.get_rid())
	var w := get_world_3d().direct_space_state; var pts: Array[Vector3] = [Vector3.ZERO]
	if a != Vector3.ZERO: pts.append(Vector3(a.x, 0, a.z) * 0.9)
	if not nage: for i in 4: pts.append(Vector3(cos(i * PI / 2), 0, sin(i * PI / 2)) * 0.5)
	for p in pts:
		var q := global_position + p; var r := w.intersect_ray(PhysicsRayQueryParameters3D.create(q + Vector3.UP * (0.95 if nage else 0.75), q + Vector3.DOWN * 4.0, 1 | 4, sauf))
		if r and r.normal.y > 0.3: y = maxf(y, r.position.y)
	return y if y > -90.0 else global_position.y - 3.0
func _tiedir(oui: bool) -> void: # elle a mange un piment : la voila allumette
	corps.get_node("braise").visible = oui; if oui: add_to_group("chaud"); Sons.jouer("chauffe", global_position); m.eclaboussure(global_position + Vector3.UP * 0.7, Color("#ffb04a"), 10)
	elif is_in_group("chaud"): remove_from_group("chaud")
	Modele.param(corps.get_node("carapace"), "couleur", Color("#ffb6a0") if oui else Color.WHITE)
func _posture(dt: float, v: float, vise: Vector3) -> void:
	marche += v * dt * 3.4; if appat and plat(vise) > 0.3 and etat in ["marche", "mange"]: cap = rotate_toward(cap, atan2(vise.x, vise.z), 3.2 * dt)
	corps.rotation.y = lerp_angle(corps.rotation.y, cap, minf(1.0, dt * 9.0)); var bouge := clampf(v / PAS, 0.0, 1.0); var veille := etat != "dort"; var nez := 0.0
	if etat == "baille": nez = -0.35 * sin(clampf(attente / 1.2, 0.0, 1.0) * PI)
	elif appat and vise.y > 1.0 and plat(vise) < 1.2: nez = -0.75   # il est juste au-dessus : le nez en l'air
	elif etat == "dort": nez = 0.16 + sin(t * 1.4) * 0.03
	corps.get_node("dort").visible = not veille; corps.get_node("eveil").visible = veille
	for n in ["tete", "dort", "eveil"]: var o: Node3D = corps.get_node(n); o.rotation.x = lerpf(o.rotation.x, nez + sin(marche) * 0.05 * bouge, minf(1.0, dt * 6.0)); o.rotation.y = sin(t * 0.9) * 0.10 if veille else 0.0
	for n in ["patteAG", "patteRD", "patteAD", "patteRG"]: corps.get_node(n).rotation.y = sin(marche + (0.0 if n in ["patteAG", "patteRD"] else PI)) * 0.5 * bouge
	corps.get_node("queue").rotation.y = sin(t * 2.0 + marche) * 0.25
	if v > 1.0 and nage: brule += dt; if brule > 0.45: brule = 0.0; m.eclaboussure(Vector3(global_position.x, m.eau, global_position.z) - Vector3(sin(cap), 0, cos(cap)), m.goutte, 3)

# ------------------------------------------------------------ le piment : un appat, une carotte, une bombe
func sent_bon() -> bool: return not mort and fin < 0.0
func manger() -> void: _quitter(); effacer()
func _quitter() -> void: m.heros.copies.erase(self); if is_instance_valid(lie) and lie: lie.lacher()
func _piment(dt: float) -> void:
	if fin >= 0.0:
		fin -= dt; if fin <= 0.0: boum()
		return
	if m.lave and m.brulant(global_position) and global_position.y < m.eau + 0.35: fin = 0.1; return
	if meche > 0.0:
		meche -= dt; var k := 1.0 - meche / MECHE; corps.scale = Vector3.ONE * (1.0 + 0.5 * k) * Vector3(1.0 + sin(t * 26.0) * 0.05 * k, 1.0 - sin(t * 26.0) * 0.05 * k, 1.0); Modele.param(corps.get_node("corps"), "couleur", Color.WHITE.lerp(Color(1.6, 1.25, 0.7), k))
		if meche <= 0.0: boum()
		return
	var chaud := false; for f in get_tree().get_nodes_in_group("chaud"): if f != self and f.global_position.distance_to(global_position) < TIEDE: chaud = true; break
	if chaud: for o in m.heros.copies: if is_instance_valid(o) and o is ObjetToundra and o.id == "glacon" and not o.mort and o.global_position.distance_to(global_position) < TIEDE: chaud = false; break   # le glacon le garde au frais
	chauffe = chauffe + dt if chaud else 0.0
	if chauffe > 0.4: allumer()
func allumer(duree := MECHE) -> void: # il gonfle, il gonfle...
	if mort or meche > 0.0: return
	meche = duree; corps.get_node("dort").visible = false; corps.get_node("eveil").visible = true; Sons.jouer("meche", global_position, 1.0, 1.0)
func eteindre() -> void: meche = 0.0; chauffe = 0.0; corps.scale = Vector3.ONE; Modele.param(corps.get_node("corps"), "couleur", Color.WHITE); corps.get_node("dort").visible = true; corps.get_node("eveil").visible = false; Sons.jouer("gresille", global_position, 0.7); m.eclaboussure(global_position, Color("#f4ecff"), 10)   # la vapeur l'a mouille
func boum() -> void:
	if mort: return
	var p := global_position + Vector3.UP * 0.3; if m.lave and m.brulant(p): p.y = maxf(p.y, m.eau + 0.3)
	manger(); visible = false; Boum.eclater(m, p)

# ------------------------------------------------------------ le geyser : il respire
static func souffle_a(ph: float) -> float: return 0.0 if ph < REPOS else (3.0 * (ph - REPOS) if ph < 3.6 else (HAUTE if ph < 5.2 else maxf(0.0, HAUTE - 4.5 * (ph - 5.2))))
func _geyser(dt: float) -> void:
	var avant_ := fmod(t, CYCLE); t += dt; var ph := fmod(t, CYCLE); var h: Heros = m.heros
	if avant_ < 1.6 and ph >= 1.6: Sons.jouer("bulles", global_position, 0.8)
	if avant_ < REPOS and ph >= REPOS: Sons.jouer("geyser", global_position)
	leve = souffle_a(ph); nuages.haut = leve; if ph > 1.6 and ph < REPOS: nuages.haut = 0.45; corps.scale = Vector3(1.0 + 0.06 * sin(t * 30.0), 1.0, 1.0 + 0.06 * cos(t * 30.0)) if ph > 1.6 and ph < REPOS else Vector3.ONE
	if passager and (not is_instance_valid(passager) or passager.mort or passager.porteur != self): passager = null
	if passager == null and ph > REPOS - 0.1 and ph < 5.2: _saisir()
	chatouille = maxf(0.0, chatouille - dt)
	if passager == null and leve > 0.3 and chatouille <= 0.0 and h.au_sol and h.plane == null and dans(h.global_position, 0.7): chatouille = 9.0; Sons.jouer("rire", h.global_position, 0.6); m.astuce("orteils", "La vapeur passe entre les orteils d'Ougo. Il lui faut un couvercle sous les pieds !")
	if passager: _porter_haut(dt)
func dans(p: Vector3, r := 0.9) -> bool: var v := p - global_position; return plat(v) < r and v.y > -0.2 and v.y < maxf(leve, 0.6) + 0.3
func _saisir() -> void: # ce qui est pose sur sa bouche, ou retombe dessus
	var r := 0.9
	for o in m.heros.copies + get_tree().get_nodes_in_group("levables"):
		if not is_instance_valid(o) or not o is Objet or o == self or o.mort or o.id in ["luciole", "ptero", "chouette", "geyser", "boulet", "os", "coquille"] or (is_instance_valid(o.porteur) and o.porteur) or (o.id == "graine" and o.pousse > 0.0) or o.tient() or o.get("plaque") == true: continue
		var v: Vector3 = o.global_position - global_position; if plat(v) < r and v.y > -0.1 and (v.y < 0.6 if leve < 0.6 else absf(v.y - leve - 0.22) < 0.5): r = plat(v); passager = o
	if passager: passager.porteur = self; passager.velocity = Vector3.ZERO; passager.lance = Vector3.ZERO; if is_instance_valid(passager.lie) and passager.lie: passager.lie.lacher()
func _porter_haut(dt: float) -> void:
	var o := passager; var h: Heros = m.heros; var l := o._charge(float(DESSUS.get(o.id, 1.2)), 1.25 if o.id == "tortue" else 0.95); var lourd := int(o.is_in_group("poids")); for c in l: lourd += int(c is Objet and c.is_in_group("poids"))
	var but: float = global_position.y + 0.22 * minf(1.0, leve * 5.0) + leve * (0.5 if lourd >= 2 else 1.0); var v := o.global_position - global_position
	if plat(v) > 0.95 or leve <= 0.02: lacher_prise(); return   # la tortue est repartie a pied, ou la vapeur retombe
	var dep := Vector3(0, clampf(but - o.global_position.y, -4.6 * dt, 3.4 * dt), 0); if not (o is ObjetVolcan and o.etat == "marche"): dep -= Vector3(v.x, 0, v.z).limit_length(1.0 * dt)
	if dep.y > 0.0: # une branche ou un plafond au-dessus : tout s'arrete
		var sauf: Array[RID] = [get_rid()]; for c in l: sauf.append(c.get_rid())
		var e := PhysicsTestMotionParameters3D.new(); e.from = o.global_transform.translated(Vector3.UP * 0.03); e.motion = Vector3(0, dep.y, 0); e.exclude_bodies = sauf
		if PhysicsServer3D.body_test_motion(o.get_rid(), e) or (h in l and h.test_move(h.global_transform, Vector3.UP * (dep.y + 0.04))): dep.y = 0.0
	o.global_position += dep
	for c in l: if c != h and not c.is_on_floor(): c.global_position += dep
	if h in l and absf(dep.y) > 0.5 * dt: h.porte = 0.2
func lacher_prise() -> void:
	if is_instance_valid(passager) and passager.porteur == self: passager.porteur = null; passager.velocity = Vector3.ZERO
	passager = null
func effacer() -> void:
	if id == "geyser": lacher_prise(); nuages.haut = 0.0
	super()
