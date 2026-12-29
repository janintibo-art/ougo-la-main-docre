class_name ObjetArchipel extends Objet
# La bulle : autour d'Ougo elle garde l'air, collee a une chose lourde elle la fait monter jusqu'a la surface.
var hote: Node3D; var creve := false
func _ready() -> void:
	super(); if id == "bulle": add_to_group("bulles"); remove_from_group("poids"); remove_from_group("liable"); collision_layer = 0; collision_mask = 0
func sur_ougo() -> bool: return hote == m.heros
func tenir(o: Node3D) -> void: # Ougo entre dedans, ou une chose lourde s'y colle
	hote = o
	if o is Heros: o.bulle = self
	elif o is Objet: o.bulle = self; o.monte = 0.0; o.floor_snap_length = 0.0
	corps.get_node("poisson").visible = not o is Heros
func _physics_process(dt: float) -> void:
	if mort: return
	t += dt
	if not is_instance_valid(hote) or (hote is Objet and hote.mort): crever(); return
	var s := 1.0 if hote is Heros else 1.12; if t > 0.4: corps.scale = Vector3(1.0 + 0.02 * sin(t * 2.6), 1.0 - 0.02 * sin(t * 2.6), 1.0 + 0.02 * sin(t * 2.6)) * s
	global_position = hote.global_position + Vector3.DOWN * (0.12 if hote is Heros else 0.25); corps.get_node("reflets").rotation.y = sin(t * 0.7) * 0.2
	if m.jeu.premiere_personne and hote is Heros: corps.visible = false
	else: corps.visible = true
func crever() -> void:
	if mort: return
	creve = true; Sons.jouer("oeuf_pop", global_position); m.eclaboussure(global_position + Vector3.UP * 0.8, Color("#d8fbff"), 16); m.heros.copies.erase(self); effacer()
func effacer() -> void:
	var o := hote; hote = null; super()
	if is_instance_valid(o) and o and o.get("bulle") == self: o.bulle = null; if o is Objet: o.floor_snap_length = 0.1
