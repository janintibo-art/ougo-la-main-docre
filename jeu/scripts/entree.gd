class_name Entree extends RefCounted
# Ce que veut le joueur, que ca vienne du clavier, de la manette, du casque ou d'un essai automatique.
var dir := Vector2.ZERO       # direction dans le monde (x, z)
var tenir_saut := false
var courir := false          # clic du stick : il court jusqu'a ce qu'il s'arrete, ou jusqu'au clic suivant
var tenir_course := false    # clavier : tant que Maj est tenue
var vise: Variant = null      # point vise en VR, sinon devant Ougo
var coups := {}               # saut, agir, peindre, effacer, liane, inverse
func coup(n: String) -> void: coups[n] = true
func prendre(n: String) -> bool:
	if coups.has(n): coups.erase(n); return true
	return false
