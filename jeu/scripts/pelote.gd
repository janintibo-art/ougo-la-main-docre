class_name Pelote extends Node3D
# Pelote de laine blanche : elle roule tout droit. Une pierre ou la tortue l'arrete, Ougo peut sauter par-dessus.
var m; var a := 0.0; var fait := 0.0; var corps: Node3D; const VITE := 6.0; const LOIN := 17.0; const R := 0.55
func _ready() -> void: add_to_group("pelotes"); corps = Modele.creer("pelote", 0.0, 0.025); add_child(corps)
func _physics_process(dt: float) -> void:
	var u := Vector3(sin(a), 0, cos(a)); var p := global_position + u * VITE * dt; fait += VITE * dt; var sol: float = maxf(m.hauteur(p.x, p.z), m.eau); if m.hauteur(p.x + u.x * R, p.z + u.z * R) > sol + 0.7 or fait > LOIN: eclater(); return
	var saute := absf(sin(fait * 1.9)) * 0.7 if m.brulant(p) else 0.0; p.y = lerpf(global_position.y, sol + R + saute, 1.0 - exp(-14.0 * dt)); global_position = p; corps.rotate(Vector3(u.z, 0, -u.x), VITE * dt / R)
	for o in m.heros.copies: if is_instance_valid(o) and o is Objet and not o.mort and o.id not in ["luciole", "ptero", "chouette", "geyser", "piment"]: var v: Vector3 = o.global_position + Vector3.UP * 0.4 - p; if absf(v.y) < 1.1 and Vector2(v.x, v.z).length() < R + (1.05 if o.id == "tortue" else 0.65): eclater(); return
	var h: Heros = m.heros; var w := h.global_position - p; if absf(w.y + 0.65) < 1.0 and w.y < 0.42 and Vector2(w.x, w.z).length() < 0.85: h.blesser(1, p); eclater()
func eclater() -> void:
	if is_queued_for_deletion(): return
	m.eclaboussure(global_position, Color("#f4f1ff"), 10); Sons.jouer("pouf", global_position, 0.6); queue_free()
