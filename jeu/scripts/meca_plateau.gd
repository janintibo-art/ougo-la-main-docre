class_name MecaPlateau extends MecaDesert
# Les choses du Plateau des Geants : totem qui lance l'eclair, oeil d'orage qui l'attend.
const PIERRES := ["totemorage", "oeilorage"]
func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0)
	match g:
		"totemorage": corps = Modele.creer("totemorage"); add_child(corps); _solide(cylindre(0.45, 1.7), 0.85); add_to_group("totems"); Tonnerre.de(m)
		"oeilorage": corps = Modele.creer("oeilorage"); add_child(corps); _solide(cylindre(0.62, 1.9), 0.95); actif = d.get("garde", false) and Etat.fait(id); corps.get_node("paupiere").rotation.x = -2.2 if actif else 0.0
func vif() -> bool: return not d.has("cond") or _conditions()
func foudre() -> void: if g == "oeilorage": reste = Tonnerre.TEMPS * 1.25
func _physics_process(dt: float) -> void:
	t += dt
	if g == "totemorage": var k: float = Tonnerre.de(m).t / Tonnerre.TEMPS if vif() else 0.0; Modele.param(corps, "allume", 0.8 * k * k); return
	reste = maxf(0.0, reste - dt); var garde: bool = d.get("garde", false) and Etat.fait(id); var ok := garde or reste > 0.0
	if not ok: for o in get_tree().get_nodes_in_group("orages"): if o.m == m and o.pleine() and o.global_position.distance_to(global_position) < 1.9: ok = true; break
	if ok != actif: actif = ok; m.etats[id] = ok; Sons.jouer("dalle" if ok else "non", global_position)
	if ok and d.get("garde", false) and not garde: Etat.faire(id); Sons.jouer("resolu", global_position); m.jeu.garder()
	corps.get_node("paupiere").rotation.x = lerpf(corps.get_node("paupiere").rotation.x, -2.2 if actif else 0.0, dt * 6.0); Modele.param(corps.get_node("oeil"), "allume", 0.5 if actif else 0.0)
