class_name ObjetArchipel extends Objet
# La bulle : autour d'Ougo elle garde l'air, collee a une chose lourde elle la fait monter jusqu'a la surface.
# Le crabe : charge, il va et vient de cote, et aucun courant ne le bouge. Le nautile : un petit bateau vivant qu'Ougo dirige.
const DOS := 0.70; const BANC := 0.34
var hote: Node3D; var creve := false
var sens := 1.0; var pause := 0.0; var calage := 0.0; var pilote := false; var cap := 0.0; var bord := 0.0
func _ready() -> void:
	super()
	if id == "bulle": add_to_group("bulles"); remove_from_group("poids"); remove_from_group("liable"); collision_layer = 0; collision_mask = 0
	if id == "crabe": for n in corps.get_children(): n.set_meta("p", n.position)
	if id == "nautile": remove_from_group("poids"); remove_from_group("liable"); collision_mask = 1 | 4; motion_mode = MOTION_MODE_FLOATING; cap = rotation.y
func _physics_process(dt: float) -> void:
	if mort: return
	match id:
		"bulle": _bulle(dt)
		"nautile": _voguer(dt)
		_: if not _marcher(dt): super(dt)
# ------------------------------------------------------------ la bulle
func tenir(o: Node3D) -> void: # Ougo entre dedans, ou une chose lourde s'y colle
	hote = o
	if o is Heros: o.bulle = self
	elif o is Objet: o.bulle = self; o.monte = 0.0; o.floor_snap_length = 0.0
	corps.get_node("poisson").visible = not o is Heros
func _bulle(dt: float) -> void:
	t += dt
	if not is_instance_valid(hote) or (hote is Objet and hote.mort): crever(); return
	var s := 1.0 if hote is Heros else 1.12; if t > 0.4: corps.scale = Vector3(1.0 + 0.02 * sin(t * 2.6), 1.0 - 0.02 * sin(t * 2.6), 1.0 + 0.02 * sin(t * 2.6)) * s
	global_position = hote.global_position + Vector3.DOWN * (0.12 if hote is Heros else 0.25); corps.get_node("reflets").rotation.y = sin(t * 0.7) * 0.2
	corps.visible = not (m.jeu.premiere_personne and hote is Heros)
func crever(accident := false) -> void: # accident : une epine, pas la main d'Ougo
	if mort: return
	var sauve: bool = accident and hote == m.heros and m.heros.sous
	creve = true; Sons.jouer("oeuf_pop", global_position); m.eclaboussure(global_position + Vector3.UP * 0.8, Color("#d8fbff"), 16); m.heros.copies.erase(self); effacer(); if sauve: m.heros.regonfler()
func effacer() -> void:
	var o := hote; hote = null
	if pilote: _debarquer(Vector3.ZERO)
	super()
	if is_instance_valid(o) and o and o.get("bulle") == self: o.bulle = null; if o is Objet: o.floor_snap_length = 0.1
# ------------------------------------------------------------ le crabe
static func cote_de(a: float) -> Vector3: return Vector3(-cos(a), 0, sin(a))   # la droite de qui regarde vers a
func _marcher(dt: float) -> bool: # vrai quand il s'occupe lui-meme de bouger
	if (is_instance_valid(bulle) and bulle) or (is_instance_valid(lie) and lie) or not is_on_floor(): vit = 0.0; return false
	var l := _charge(DOS, 0.95); var h: Heros = m.heros; var ougo: bool = h in l; attente = attente + dt if not l.is_empty() else 0.0; pause = maxf(0.0, pause - dt)
	for x in l: x.agrippe = 0.2   # il ne lache jamais rien : le courant ne prend pas ce qu'il porte
	if l.is_empty(): sens = 1.0
	var a := cote_de(rotation.y) * sens
	if attente > 0.35 and pause == 0.0 and not _passe(a): sens = -sens; a = -a; pause = 0.7; vit = 0.0; Sons.jouer("dalle", global_position, 0.4)
	vit = move_toward(vit, 2.4 if attente > 0.35 and pause == 0.0 else 0.0, 10.0 * dt); _trotter(dt)
	if vit < 0.05: return false
	t += dt; collision_mask = (1 | 4) if ougo else (1 | 4 | 2); velocity = Vector3(a.x * vit, maxf(velocity.y - 22.0 * dt, -20.0), a.z * vit); var p0 := global_position; move_and_slide(); var dep := global_position - p0
	calage = calage + dt if Vector2(dep.x, dep.z).length() < 0.3 * vit * dt else 0.0
	if calage > 0.12: calage = 0.0; vit = 0.0; sens = -sens; pause = 0.7; Sons.jouer("dalle", global_position, 0.4)
	for x in l: if x is Objet and not x.is_on_floor(): x.global_position += dep
	if ougo: h.porte = 0.2
	return true
func _passe(a: Vector3) -> bool: var p := global_position + a * 0.85; return m.sommet(p, global_position.y + 0.6, global_position.y - 0.7) > -50.0
func _trotter(_dt: float) -> void:
	var k := clampf(vit / 2.4, 0.0, 1.0)
	for n in corps.get_children():
		if n.name.begins_with("jambe"): n.rotation.z = sin(t * 16.0 + float(int(String(n.name).right(1))) * 2.1 + (1.6 if n.name.contains("G") else 0.0)) * 0.35 * k
		elif n.name.begins_with("pince"): n.position.y = n.get_meta("p").y + sin(t * 3.0 + n.get_meta("p").x) * 0.03
# ------------------------------------------------------------ le nautile
func tient() -> bool: return pilote
func siege() -> Vector3: return global_position + Vector3.UP * (BANC - 0.10)
func _voguer(dt: float) -> void:
	if m.lave and m.brulant(global_position): # la lave est trop chaude pour lui : il file
		if pilote: m.heros.monture = null
		Sons.jouer("gresille", global_position); m.eclaboussure(global_position + Vector3.UP * 0.3, m.goutte, 12); m.astuce("nautile_lave", "La lave est bien trop chaude pour un nautile."); m.heros.copies.erase(self); effacer(); return
	t += dt; var h: Heros = m.heros; var p0 := global_position; var y: float = m.eau - 0.02 + sin(t * 1.7) * 0.03
	if pilote and h.monture != self: pilote = false; attente = -0.9; bord = 0.0
	var v := Vector3.ZERO; var charge := _charge(BANC, 1.3)
	if pilote:
		var d: Vector2 = h.e.dir.limit_length(1.0) if not h.bloque else Vector2.ZERO; var flot: Vector3 = m.courant(p0); v = Vector3(d.x, 0, d.y) * 5.4 + flot
		if d.length() > 0.2: cap = lerp_angle(cap, atan2(d.x, d.y), 1.0 - exp(-5.0 * dt))
		if flot.length() > 2.0: h.porte = 0.2
		var a := Vector3(d.x, 0, d.y).normalized(); bord = bord + dt if d.length() > 0.5 and not _eau_libre(a, 1.7) else 0.0
		if bord > 0.3: var q := _rive(a); bord = 0.0; if q != Vector3.ZERO: _debarquer(a); return
	else: _embarquer(dt)
	velocity.x = move_toward(velocity.x, v.x, 9.0 * dt); velocity.z = move_toward(velocity.z, v.z, 9.0 * dt); velocity.y = (y - p0.y) * 6.0; move_and_slide(); var pas := global_position - p0; var large := v.length() * dt + 0.06; if pas.length() > large: global_position = p0 + pas.normalized() * large   # une paroi le repousse : en douceur, la vue du casque suit
	vit = Vector2(velocity.x, velocity.z).length()
	if global_position.y > m.eau + 0.5: global_position.y = m.eau + 0.5
	rotation.y = cap; corps.rotation.x = lerpf(corps.rotation.x, -vit * 0.014 + sin(t * 1.3) * 0.02, dt * 4.0); corps.get_node("voile").rotation.y = sin(t * 1.9) * 0.10; corps.get_node("voile").scale.z = 1.0 + vit * 0.10
	for x in charge: if x is Objet and not x.is_on_floor(): x.global_position += global_position - p0
	brule += dt; if vit > 1.5 and brule > 0.2: brule = 0.0; m.eclaboussure(Vector3(p0.x, m.eau, p0.z) - avant() * 1.3, Color("#e8fffb"), 4)
func _embarquer(dt: float) -> void: # tomber dedans, ou marcher vers lui depuis le bord
	var h: Heros = m.heros; var e := (global_position - h.global_position) * Vector3(1, 0, 1); var dy := h.global_position.y - global_position.y; attente = minf(attente, 0.0) + dt if attente < 0.0 else attente
	if attente < 0.0 or h.monture != null or h.bloque or h.sous or h.lie != null or h.plane != null or dy < -0.9 or dy > 1.9: return
	var dedans := e.length() < 1.05 and dy < 0.8 and h.velocity.y <= 0.5; var vers: bool = h.au_sol and e.length() < 2.5 and h.e.dir.length() > 0.4 and Vector2(e.x, e.z).normalized().dot(h.e.dir.normalized()) > 0.75
	attente = attente + dt if dedans or vers else 0.0
	if attente > (0.05 if dedans else 0.25): attente = 0.0; pilote = true; h.monter(self); Sons.jouer("plouf", global_position, 0.5); m.astuce("nautile", "Le nautile va où tu le guides. Pousse vers une rive pour descendre.")
func _rive(a: Vector3) -> Vector3: # un sol a portee de saut, droit devant
	for r: float in [1.6, 2.1, 2.6, 3.1]:
		var q := global_position + a * r; var y: float = m.sommet(q, m.eau + 2.4, m.eau - 0.4); if y > -50.0 and y < m.eau + 1.5: return Vector3(q.x, y, q.z)
	return Vector3.ZERO
func _debarquer(a: Vector3) -> void:
	var h: Heros = m.heros; pilote = false; attente = -0.9; vit = 0.0; velocity = Vector3.ZERO
	if h.monture == self: h.monture = null; h.corps.rotation.x = 0.0; h.global_position.y += 0.4; h.velocity = a * 5.4 + Vector3.UP * (7.2 if a != Vector3.ZERO else 0.0); if a != Vector3.ZERO: Sons.jouer("saut", h.global_position)
