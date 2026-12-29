class_name MecaPlateau extends MecaDesert
# Les choses du Plateau des Geants : totem qui lance l'eclair, oeil d'orage qui l'attend.
const PIERRES := ["totemorage", "oeilorage", "haie", "caillou", "cailloutin", "accord", "silence", "porteur"]
var ouvert := 0.0
func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0)
	match g:
		"totemorage": corps = Modele.creer("totemorage"); add_child(corps); _solide(cylindre(0.45, 1.7), 0.85); add_to_group("totems"); Tonnerre.de(m)
		"oeilorage": corps = Modele.creer("oeilorage"); add_child(corps); _solide(cylindre(0.62, 1.9), 0.95); actif = d.get("garde", false) and Etat.fait(id); corps.get_node("paupiere").rotation.x = -2.2 if actif else 0.0
		"haie": corps = Modele.creer("haiepierre"); add_child(corps); _solide(boite(Vector3(4.4, 2.7, 0.7)), 1.35, 1 | 16); fini = Etat.fait(id); if fini: _couchee()
		"caillou":
			corps = Modele.creer("caillougeant"); add_child(corps); _solide(cylindre(1.1, 1.5), 0.75); add_to_group("interactif"); portee = 2.5; fini = Etat.fait(id); actif = fini or _conditions(); ouvert = 1.0 if actif else 0.0; Modele.param(corps.get_node("caillou"), "couleur", Color(d.c)); corps.get_node("caillou").visible = not fini; _doigts()
			for i in d.get("fils", []).size(): var x := MecaFalaises.new(); x.m = m; x.d = {"g": "fil", "id": d.cond[i]}; add_child(x); x._perles(d.fils[i], global_position + Vector3.UP * 1.2)
		"cailloutin": corps = Modele.creer("cailloutin"); add_child(corps); add_to_group("interactif"); portee = 1.6; if Etat.fait(id): queue_free()
		"accord", "silence": fini = Etat.fait(id)
		"porteur": corps = Modele.creer("porteur", 0.0, 0.03); add_child(corps); _solide(cylindre(0.85, 3.1), 1.55); corps.get_node("veille").visible = false; Modele.param(corps, "pale", 0.45); add_to_group("interactif"); portee = 2.3; fini = Etat.fait(id); if fini: queue_free()
func _couchee() -> void: corps.get_node("debout").visible = false; corps.get_node("couche").visible = true; coll.collision_layer = 0
func coucher() -> void: fini = true; _couchee(); Etat.faire(id); Sons.jouer("menhir_pas", global_position); m.poussiere(global_position); m.eclaboussure(global_position + Vector3.UP, Color("#8d74d8"), 18); m.jeu.garder()
func _doigts() -> void: corps.get_node("doigts").position.y = -1.75 * ouvert
func invite() -> String:
	match g:
		"caillou": return "" if fini else ("Prendre le caillou" if actif else "Regarder la main de pierre")
		"cailloutin": return "" if fini else "Ramasser le petit caillou"
		"porteur": return "" if fini else "Le secouer un peu"
	return ""
func agir(h: Heros) -> void:
	match g:
		"caillou":
			if not actif: m.hud.parler("Ougo", ["Une main de pierre. Elle serre fort. Elle n'a pas l'air méchante, elle a l'air crispée.", "Suivons ses colliers de perles : ils disent où aller."]); return
			fini = true; Etat.faire(id); h.geste = 1.2; Sons.jouer("gagne", h.global_position); m.eclaboussure(global_position + Vector3.UP, Color(d.c), 20); var p: Node3D = corps.get_node("caillou"); var w := create_tween(); w.tween_property(p, "position:y", p.position.y + 1.6, 0.9).set_trans(Tween.TRANS_BACK); w.tween_property(p, "scale", Vector3.ONE * 0.02, 0.3); w.tween_callback(p.hide)
			var n := 0; for b in m.d.buts: n += int(Etat.fait(b[0]))
			m.hud.gain(d.nom + " !", "Il en reste %d à trouver." % (m.d.buts.size() - n) if n < m.d.buts.size() else m.d.buts_finis); m.jeu.garder()
		"porteur": m.hud.parler("Ougo", ["Rrrrron. Il ne sent rien du tout.", "Un menhir, ça se réveille au tonnerre. Il lui faudrait un bel éclair." if not d.has("cond") else "Il dort sur ses deux oreilles. Il faut les réveiller toutes les deux, en même temps."]); Sons.jouer("porteur_baille", global_position, 0.5)
		"cailloutin":
			fini = true; Etat.faire(id); h.geste = 0.6; Sons.jouer("ambre", global_position); m.eclaboussure(global_position + Vector3.UP * 0.4, Color("#c9bce6"), 10); var c := range(1, 6).filter(func(i: int) -> bool: return Etat.fait("pg_petit_%d" % i)).size()
			m.hud.toast("Un petit caillou sans géant ! (%d sur 5)" % c); m.jeu.garder(); queue_free()
func vif() -> bool: return not d.has("cond") or _conditions()
func foudre() -> void:
	if g == "oeilorage": reste = Tonnerre.TEMPS * 1.25
	elif g == "porteur" and not d.has("cond"): _reveiller()
func _reveiller() -> void: # il ouvre les yeux, s'etire, et s'en va prendre son service
	if fini: return
	fini = true; Etat.faire(id); corps.get_node("dort").visible = false; corps.get_node("veille").visible = true; Modele.param(corps, "pale", 0.0); Sons.jouer("porteur_baille", global_position); m.eclaboussure(global_position + Vector3.UP * 2.4, Color("#fff3b0"), 20); m.secousse(0.25)
	var n := 0; for b in m.d.buts: n += int(Etat.fait(b[0]))
	m.hud.gain(["Le premier Porteur est réveillé !", "Le deuxième Porteur est réveillé !", "Le troisième Porteur est réveillé !"][int(id.right(1)) - 1], ["« Hein ? C'est déjà mon tour ? »", "« J'écoutais. J'écoutais très fort. »", "« Encore cinq minutes. Non ? Bon. »"][int(id.right(1)) - 1]); m.jeu.garder(); coll.collision_layer = 0
	var w := create_tween(); w.tween_property(corps, "scale", Vector3(0.9, 1.18, 0.9), 0.7).set_trans(Tween.TRANS_BACK); w.tween_property(corps, "scale", Vector3.ONE, 0.3); w.tween_interval(0.6); w.tween_property(corps, "position:y", -4.0, 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); w.tween_callback(queue_free)
	var ici := global_position; m.plus_tard(1.7, func() -> void: Sons.jouer("menhir_pas", ici); m.secousse(0.2))
func _physics_process(dt: float) -> void:
	t += dt
	if g == "totemorage": var k: float = Tonnerre.de(m).t / Tonnerre.TEMPS if vif() else 0.0; Modele.param(corps, "allume", 0.8 * k * k); return
	if g == "haie": return
	if g == "caillou":
		if not actif and _conditions(): actif = true; Sons.jouer("porte", global_position); m.hud.toast("La main de pierre se détend enfin.")
		if actif and ouvert < 1.0: ouvert = minf(1.0, ouvert + dt * 0.8); _doigts()
		return
	if g == "cailloutin": corps.position.y = absf(sin(t * 3.0)) * 0.07; corps.rotation.z = sin(t * 3.0) * 0.08; return
	if g == "accord": # tout en meme temps, une seule fois
		if not fini and _conditions(): fini = true; Etat.faire(id); Sons.jouer("resolu", m.heros.global_position); m.jeu.garder()
		return
	if g == "silence": # l'oeil a vu l'eclair, puis plus rien pendant deux coups : quelqu'un lui fait de l'ombre
		if fini: return
		if m.est_actif(d.oeil): actif = true; reste = 3.6
		elif actif: reste -= dt; if reste <= 0.0: fini = true; Etat.faire(id); Sons.jouer("resolu", m.heros.global_position); m.jeu.garder()
		return
	if g == "porteur":
		if fini: return
		corps.scale = Vector3(1.0 + 0.012 * sin(t * 1.6), 1.0 - 0.015 * sin(t * 1.6), 1.0 + 0.012 * sin(t * 1.6))
		if d.has("cond"):
			if _conditions(): _reveiller()
			return
		for o in get_tree().get_nodes_in_group("orages"): if o.m == m and o.pleine() and o.global_position.distance_to(global_position) < 2.6: _reveiller(); return
		return
	reste = maxf(0.0, reste - dt); var garde: bool = d.get("garde", false) and Etat.fait(id); var ok := garde or reste > 0.0
	if not ok: for o in get_tree().get_nodes_in_group("orages"): if o.m == m and o.pleine() and o.global_position.distance_to(global_position) < 2.2: ok = true; break
	if ok != actif: actif = ok; m.etats[id] = ok; Sons.jouer("dalle" if ok else "non", global_position)
	if ok and d.get("garde", false) and not garde: Etat.faire(id); Sons.jouer("resolu", global_position); m.jeu.garder()
	corps.get_node("paupiere").rotation.x = lerpf(corps.get_node("paupiere").rotation.x, -2.2 if actif else 0.0, dt * 6.0); Modele.param(corps.get_node("oeil"), "allume", 0.5 if actif else 0.0)
