class_name TerrainCuit extends Resource
@export var n := 0
@export var pas := 0.5
@export var taille := 160.0
@export var hauteurs: PackedFloat32Array
@export var masque: PackedColorArray
@export var morceaux: Array[ArrayMesh] = []

func hauteur(x: float, z: float) -> float:
	var fx := clampf((x + taille / 2) / pas, 0.0, n - 1.001); var fz := clampf((z + taille / 2) / pas, 0.0, n - 1.001)
	var i := int(fx); var j := int(fz); fx -= i; fz -= j; var a := j * n + i
	return lerpf(lerpf(hauteurs[a], hauteurs[a + 1], fx), lerpf(hauteurs[a + n], hauteurs[a + n + 1], fx), fz)
func teinte(x: float, z: float) -> Color:
	return masque[clampi(roundi((z + taille / 2) / pas), 0, n - 1) * n + clampi(roundi((x + taille / 2) / pas), 0, n - 1)]
func glace(x: float, z: float) -> bool: return teinte(x, z).a < 0.5
func pente(x: float, z: float) -> float:
	return maxf(absf(hauteur(x + 0.7, z) - hauteur(x - 0.7, z)), absf(hauteur(x, z + 0.7) - hauteur(x, z - 0.7)))
func texture() -> ImageTexture:
	return ImageTexture.create_from_image(Image.create_from_data(n, n, false, Image.FORMAT_RF, hauteurs.to_byte_array()))
