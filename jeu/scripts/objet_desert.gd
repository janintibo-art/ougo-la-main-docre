class_name ObjetDesert extends ObjetVolcan
# Les trois empreintes du Desert : le grillon timide, l'os-relais, la coquille-berceau.
const PEUR := 4.5; const REPRISE := 4.8; const ATTEND := 0.5   # il se tait ; il reprend, apres une demi-seconde
var chante := false; var seul := 0.0; var liens := {}; var source := Vector3.ZERO; var hote: ObjetDesert; var habitee := false; var portee := 1.7
var voix: Ronds; var crainte: Ronds; var bruit_t := 0.0; var gonfle := 0.0; var bande := 0.0

func _ready() -> void:
	super()
	match id:
		"grillon": add_to_group("legers"); add_to_group("chanteurs"); voix = Ronds.creer(m, Chant.VOIX, Color("#3fe0d0")); add_child(voix); crainte = Ronds.creer(m, PEUR, Color("#ff9a3a"), false); add_child(crainte); _mine(false)
		"os": add_to_group("conducteurs"); collision_mask = 1 | 4; forme.shape = MecaDesert.dos_ane(3.6, 0.40); forme.position = Vector3.ZERO; corps.get_node("flammeb").visible = false
		"coquille": add_to_group("interactif"); collision_mask = 1 | 4; forme.shape = Mecanisme.cylindre(0.65, 1.0); forme.position.y = 0.5; for n in ["nez", "antennes"]: corps.get_node(n).visible = false
func _physics_process(dt: float) -> void:
	if mort: return
	match id:
		"grillon":
			if is_instance_valid(porteur) and porteur is Objet and porteur.enfoui > 0.0: _antennes(); collision_layer = 0   # celui qui le porte sous le sable ne bute pas sur lui
			else:
				if collision_layer == 0 and hote == null: collision_layer = 4
				super(dt)
			if not mort and global_position.y < m.eau - 0.5 and m.hauteur(global_position.x, global_position.z) < m.eau - 0.5: m.plouf(global_position, 0.6); m.heros.copies.erase(self); m.hud.toast("Un grillon, ça ne nage pas ! Il lui faut un radeau."); effacer(); return
			if not mort: _chanter(dt)
		"os": super(dt); _vibrer(dt)
		"coquille":
			corps.visible = not (habitee and m.jeu.premiere_personne)   # au casque, dans la peau d'Ougo, elle boucherait la vue
			if hote and (not is_instance_valid(hote) or hote.mort): decouvrir()
			if hote: t += dt; global_position = hote.global_position; corps.rotation.z = sin(t * 9.0) * 0.05 * float(hote.chante); corps.position.y = absf(sin(t * 9.0)) * 0.05 * float(hote.chante)
			else: super(dt); if habitee: corps.rotation.z = sin(t * 2.0) * 0.02; if not _assise(): m.heros.sortir_coquille()
func tient() -> bool: return habitee or (hote != null and is_instance_valid(hote)) or super()
func mou() -> bool: return (id in ["os", "coquille"] and m.danse_en(global_position)) or super()

# ------------------------------------------------------------ le grillon : il chante quand il se croit seul
func sentir(dt: float) -> void: # appele par la passe du chant
	if mort: chante = false; return
	var h: Heros = m.heros; var avant_ := chante; var v := h.global_position - global_position
	if hote or h.monture is ObjetDesert or absf(v.y) > 8.0: seul += dt; chante = chante or seul > ATTEND
	else:
		var e := plat(v)
		if e < PEUR: seul = 0.0; chante = false
		elif e > REPRISE: seul += dt; chante = chante or seul > ATTEND
		elif not chante: seul = 0.0
	if avant_ != chante: _mine(chante); if not chante: Sons.jouer("grillon_peur", global_position, 0.8)
func _mine(oui: bool) -> void: corps.get_node("tete").visible = oui; corps.get_node("cache").visible = not oui; corps.get_node("flammev").visible = oui; bruit_t = 0.0
func _chanter(dt: float) -> void:
	var e := plat(m.heros.global_position - global_position); gonfle = lerpf(gonfle, float(chante), minf(1.0, dt * 8.0)); var c := absf(sin(t * 9.0)) * gonfle
	corps.visible = hote == null; corps.scale = Vector3(1.0 + 0.10 * c, 1.0 + 0.16 * c - 0.22 * (1.0 - gonfle), 1.0 + 0.10 * c); corps.get_node("antennes").rotation.z = sin(t * 18.0) * 0.15 * gonfle; corps.get_node("antennes").rotation.x = 0.7 * (1.0 - gonfle)
	voix.montrer(global_position, chante and e < 45.0, dt); crainte.montrer(global_position, hote == null and e > 3.0 and e < 7.0 and not m.heros.monture is ObjetDesert, dt)
	bruit_t -= dt; if chante and bruit_t <= 0.0: bruit_t = 1.0; if e < 40.0: Sons.jouer("grillon", global_position, 0.55, 1.0)
func _antennes() -> void: # sur le dos d'une chose qui passe sous le sable : seules les antennes depassent
	t += get_physics_process_delta_time(); global_position = porteur.global_position + Vector3.UP * maxf(DESSUS.get(porteur.id, 0.8) - porteur.enfoui, -0.42)

# ------------------------------------------------------------ l'os-relais : ce qui entre par un bout sort par l'autre
func ligne() -> Array: var a := avant() * 1.8; return [global_position - a, global_position + a]
func sonner() -> void: corps.get_node("flammeb").visible = chante; bande = 0.0; if chante: Sons.jouer("os_chante", global_position, 0.8)
func _vibrer(dt: float) -> void: # la bande turquoise le parcourt dans le sens du chant
	if not chante: return
	bande = minf(1.0, bande + dt * 4.0); var f: Node3D = corps.get_node("flammeb"); var s := signf((source - global_position).dot(avant())); f.scale.z = maxf(0.02, bande); f.position.z = s * 1.8 * (1.0 - bande)

# ------------------------------------------------------------ la coquille-berceau
func couvrir(g: ObjetDesert) -> void:
	hote = g; g.hote = self; for o: ObjetDesert in [self, g]:
		for x in ["liable", "legers", "interactif"]: if o.is_in_group(x): o.remove_from_group(x)
		if is_instance_valid(o.lie) and o.lie: o.lie.lacher()
	g.collision_layer = 0; g.add_collision_exception_with(self); add_collision_exception_with(g); global_position = g.global_position; corps.get_node("antennes").visible = true; Sons.jouer("coquille", global_position)
func decouvrir() -> void: # le grillon est parti : la coquille redevient libre
	hote = null; corps.get_node("antennes").visible = false; corps.position = Vector3.ZERO; corps.rotation = Vector3.ZERO; add_to_group("liable"); add_to_group("interactif")
func _assise() -> bool: # posee sur le vrai sol, une mare ou la colonne d'un sablier
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.3, global_position + Vector3.DOWN * 0.35, 1 | 4, [get_rid()])); return not r.is_empty() and (r.collider == m.terre or r.collider.has_meta("berceau"))
func invite() -> String: return "" if id != "coquille" or hote or habitee or (is_instance_valid(lie) and lie) or not _assise() or m.heros.global_position.y > global_position.y + 0.8 or m.heros.barre(global_position) or not _libre() else "Se blottir dedans"
func _libre() -> bool: return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(m.heros.global_position + Vector3.UP * 0.6, global_position + Vector3.UP * 0.6, 1 | 16)).is_empty()   # ni porte ni mur entre Ougo et elle
func agir(h: Heros) -> void: h.monter(self); habitee = true; remove_from_group("liable"); h.collision_layer = 0; corps.get_node("nez").visible = true; Sons.jouer("coquille", global_position); m.eclaboussure(global_position + Vector3.UP * 0.6, Color("#ffd9e8"), 8); rebond()
func siege() -> Vector3: return global_position + Vector3.UP * 0.05
func vider() -> void: habitee = false; corps.get_node("nez").visible = false; corps.rotation = Vector3.ZERO; if not mort: add_to_group("liable")
func effacer() -> void:
	if habitee: m.heros.sortir_coquille()
	if hote and is_instance_valid(hote): # l'un part, l'autre reste
		var o := hote; hote = null
		if id == "grillon": o.decouvrir()
		else: o.hote = null; o.collision_layer = 4; o.add_to_group("liable"); o.add_to_group("legers"); o.remove_collision_exception_with(self)
	if chante: chante = false
	super()
