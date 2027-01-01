class_name MecaGlisse extends Mecanisme
# La course de la Tres Grande Glissade : elle part toute seule quand le traineau passe le fanion, un anneau rate n'arrete rien, et on compte a l'arrivee.
const VUS := 4          # combien d'anneaux se montrent d'avance
const ELAN := 1.6       # ce que donne un anneau
const OR := Color("#ffd23f"); const CIEL := Color("#4fc8ff")
var r: GDScript; var rang := -1; var pris := 0; var duree := 0.0; var s := 0.0; var ici := 0; var ronds: Array[MeshInstance3D] = []; var suite := 0

func _ready() -> void:
	g = d.g; id = d.id; r = m.region; add_to_group("glisse"); var to := TorusMesh.new(); to.inner_radius = 1.25; to.outer_radius = 1.62; to.rings = 24; to.ring_segments = 8
	for i in VUS: var x := MeshInstance3D.new(); x.mesh = to; x.top_level = true; x.visible = false; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(x); ronds.append(x)
	for q: float in [6.0, r.arrivee]: for c: float in [-1.0, 1.0]: # deux fanions au depart, deux a l'arrivee
		var f := Modele.creer("fanion"); f.top_level = true; f.scale = Vector3.ONE * 1.5; add_child(f); var w: Vector2 = r.plat(q) + r.cote(q) * c * 5.4; f.global_position = Vector3(w.x, m.hauteur(w.x, w.y), w.y)
func invite() -> String: return ""
func total() -> int: return r.anneaux.size()
func _avance(p: Vector3) -> void: # ou en est-il sur la piste ? Autour de sa derniere place, et partout s'il s'est ecarte
	var l: PackedVector3Array = r.trace; var b := 1e9; var n := ici
	for i in range(maxi(ici - 12, 0), mini(ici + 30, l.size())): var e := l[i].distance_squared_to(p); if e < b: b = e; n = i
	if b > 200.0: for i in l.size(): var e := l[i].distance_squared_to(p); if e < b: b = e; n = i
	ici = n; var k := mini(n, l.size() - 2); var a := l[k]; var u := l[k + 1] - a; s = r.longueurs[k] + Vector2(p.x - a.x, p.z - a.z).dot(Vector2(u.x, u.z).normalized())
func _physics_process(dt: float) -> void:
	t += dt; var h: Heros = m.heros
	if h == null: return
	var avant := s; _avance(h.global_position)
	if h.monture and h.monture.vit > 1.0 and h.monture.vit < 9.5 and h.monture.air <= 0.0 and s < r.arrivee and h.e.dir.y * cos(h.monture.cap) + h.e.dir.x * sin(h.monture.cap) > -0.5: h.monture.vit += 3.0 * dt   # reparti du milieu de la piste, il a toujours assez d'elan pour le tremplin
	if h.monture and avant < 6.0 and s >= 6.0 and s < 30.0: _depart()
	m.hud.degage = rang >= 0 and duree > 5.0 and h.monture != null
	if rang < 0: return
	duree += dt
	while rang < total() and s > r.anneaux[rang][0] + 2.5: rang += 1; suite = 0   # rate : au suivant
	if rang < total():
		var q: Array = r.anneaux[rang]
		if h.monture and (h.global_position + Vector3.UP * 0.7).distance_to(q[1]) < (2.5 if q[2] else 1.95):
			rang += 1; pris += 1; suite += 1; h.monture.vit = maxf(h.monture.vit, minf(h.monture.vit + ELAN, m.d.croisiere)); Sons.jouer("ambre", h.global_position, 1.0, 1.0 + 0.05 * mini(suite, 14)); m.eclaboussure(q[1], CIEL if q[2] else OR, 12)
	_montrer(); m.hud.compte = "%d / %d" % [pris, total()]
	if s >= r.arrivee: _arrivee()
func vers() -> float: # l'angle de la vue qui regarde la piste un peu plus loin ; INF quand il n'y a rien a suivre
	if not m.heros.monture or s < 0.0 or s > r.arrivee + 12.0: return INF
	var a: Vector2 = r.plat(s + 14.0) - r.plat(s + 2.0); return atan2(-a.x, -a.y)
func raideur(x: float) -> float: return atan((r.talus(x - 4.0) - r.talus(x + 4.0)) / 8.0)   # l'angle de la pente, positif en descente
func colle(p: Vector3) -> bool:
	if Vector2(p.x, p.z).distance_to(r.plat(s)) > 7.0: return false
	if s < 46.0: return true
	for q in r.RAIDES: if q[3] and s > q[0] - 6.0 and s < q[0] + q[1] + 6.0: return true
	return false
func raideur_ici() -> float: return raideur(s)
func _montrer() -> void:
	for i in VUS:
		var x := ronds[i]; var n := rang + i; x.visible = rang >= 0 and n < total()
		if not x.visible: continue
		var q: Array = r.anneaux[n]; var a: Vector2 = r.plat(q[0] + 1.0) - r.plat(q[0] - 1.0); x.global_position = q[1]; x.global_basis = Basis(Vector3.UP, atan2(a.x, a.y)) * Basis(Vector3.RIGHT, PI / 2.0 + (0.0 if q[2] else raideur(q[0]))) * Basis.from_scale(Vector3.ONE * ((1.3 if q[2] else 1.0) * (1.0 + (0.06 * sin(t * 6.0) if i == 0 else 0.0)))); x.material_override = _teinte(q[2])
static var teintes := {}
static func _teinte(ciel: bool) -> Material:
	if not teintes.has(ciel): teintes[ciel] = BulleBlanche.uni(CIEL if ciel else OR)
	return teintes[ciel]
func _depart() -> void: rang = 0; pris = 0; suite = 0; duree = 0.0; Sons.jouer("depart", m.heros.global_position); m.hud.toast("C'est parti ! Vise les anneaux !")
func _arrivee() -> void:
	rang = -1; _montrer(); m.hud.degage = false; m.hud.compte = ""; var neuf := ""; var n := total()
	for q in [["glisse_bois", n / 3, "de bois"], ["glisse_os", n * 2 / 3, "d'os"], ["glisse_ambre", n * 9 / 10, "d'ambre"]]:
		if pris >= q[1] and not Etat.fait(q[0]): Etat.faire(q[0]); neuf = q[2]
	var dit := "%d anneaux sur %d, en %d secondes." % [pris, n, ceili(duree)]
	if neuf: m.hud.gain("La médaille %s !" % neuf, dit); Sons.jouer("gagne", m.heros.global_position); m.jeu.garder()
	else: m.hud.toast("Arrivée ! " + dit); Sons.jouer("resolu", m.heros.global_position)
