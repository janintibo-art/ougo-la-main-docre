class_name Empreintes
# Catalogue des choses qu'Ougo sait recopier. Ajouter une ligne ici suffit pour une nouvelle empreinte.
# cout = pots d'ocre, d = distance de pose devant Ougo, boite = taille de collision, h = centre de la boite
const TOUT := {
	"bloc": {"nom": "Bloc de pierre", "cout": 1, "d": 1.45, "boite": Vector3(1.18, 1.2, 1.18), "h": 0.6, "aide": "Pour grimper, ou pour peser sur une dalle."},
	"rondin": {"nom": "Rondin", "cout": 1, "d": 2.6, "boite": Vector3(0.8, 0.8, 3.8), "h": 0.42, "flotte": true, "aide": "Il flotte. Pose-le sur l'eau pour traverser."},
	"tambour": {"nom": "Tambour bondissant", "cout": 1, "d": 1.5, "boite": Vector3(1.4, 0.62, 1.4), "h": 0.31, "aide": "Saute dessus pour rebondir très haut."},
	"feu": {"nom": "Feu de camp", "cout": 1, "d": 1.7, "boite": Vector3(0.9, 0.35, 0.9), "h": 0.17, "aide": "Il brûle les ronces et allume les vasques."},
	"champilampe": {"nom": "Champilampe", "cout": 1, "d": 1.4, "boite": Vector3(0.6, 1.0, 0.6), "h": 0.5, "aide": "Il éclaire le noir et réveille les yeux de cristal."},
	"raptounet": {"nom": "Raptounet", "cout": 2, "d": 1.5, "bete": true, "aide": "Un petit ami qui chasse les Griffouilles."},
	"mammouton": {"nom": "Mammouton", "cout": 3, "d": 1.8, "bete": true, "aide": "Il fonce tout droit et brise les murs fissurés."},
	"ptero": {"nom": "Ptéroplume", "cout": 2, "d": 0.0, "aide": "Tiens-le et saute de haut pour planer."},
}
