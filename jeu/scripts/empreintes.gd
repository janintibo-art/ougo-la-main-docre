class_name Empreintes
# Catalogue des choses qu'Ougo sait recopier. Ajouter une ligne ici suffit pour une nouvelle empreinte.
# cout = pots d'ocre, d = distance de pose devant Ougo, boite = taille de collision, h = centre de la boite
const FAMILLES := [   # pour la page des empreintes ; chaque empreinte est dans une seule famille (essai e179)
	["Grimper et peser", ["bloc", "tambour", "graine", "grenouille", "geyser", "marcheur"]],
	["Traverser", ["rondin", "filant", "lianepont", "tortue", "nuagedodu", "bulle", "nautile"]],
	["Porter et voler", ["ptero", "scarabee", "glacon", "traineau", "chouette", "crabe", "oeufballon"]],
	["Feu et lumière", ["feu", "champilampe", "luciole", "piment", "orage", "miroir"]],
	["Amis et souffles", ["raptounet", "mammouton", "grillon", "os", "coquille", "eventail"]]]
const TOUT := {
	"bloc": {"nom": "Bloc de pierre", "cout": 1, "d": 1.45, "boite": Vector3(1.18, 1.2, 1.18), "h": 0.6, "aide": "Pour grimper, ou pour peser sur une dalle."},
	"rondin": {"nom": "Rondin", "cout": 1, "d": 2.6, "boite": Vector3(0.8, 0.8, 3.8), "h": 0.42, "flotte": true, "aide": "Il flotte. Pose-le sur l'eau pour traverser."},
	"tambour": {"nom": "Tambour bondissant", "cout": 1, "d": 1.5, "boite": Vector3(1.4, 0.62, 1.4), "h": 0.31, "aide": "Saute dessus pour rebondir très haut."},
	"feu": {"nom": "Feu de camp", "cout": 1, "d": 1.7, "boite": Vector3(0.9, 0.35, 0.9), "h": 0.17, "aide": "Il brûle les ronces et allume les vasques."},
	"champilampe": {"nom": "Champilampe", "cout": 1, "d": 1.4, "boite": Vector3(0.6, 1.0, 0.6), "h": 0.5, "aide": "Il éclaire le noir et réveille les yeux de cristal."},
	"raptounet": {"nom": "Raptounet", "cout": 2, "d": 1.5, "bete": true, "aide": "Un petit ami qui chasse les Griffouilles et les Grignotes."},
	"mammouton": {"nom": "Mammouton", "cout": 3, "d": 1.8, "bete": true, "aide": "Il fonce tout droit et brise les murs fissurés."},
	"filant": {"nom": "Nénuphar filant", "cout": 1, "d": 2.2, "boite": Vector3(2.2, 0.24, 2.2), "h": 0.0, "flotte": true, "cale": 0.12, "eau": true, "aide": "Peins-le sur l'eau et monte dessus : il file tout droit."},
	"grenouille": {"nom": "Grenouille ressort", "cout": 2, "d": 1.5, "boite": Vector3(1.05, 0.8, 1.05), "h": 0.4, "aide": "Elle lance loin devant elle Ougo, ou la pierre posée sur son dos."},
	"luciole": {"nom": "Luciole", "cout": 1, "d": 0.0, "suit": true, "aide": "Elle te suit partout et éclaire autour de toi."},
	"lianepont": {"nom": "Liane-pont", "cout": 1, "d": 1.6, "pont": true, "boite": Vector3(1.6, 0.5, 3.0), "h": 0.25, "aide": "Elle s'accroche au-dessus du vide, jusqu'à huit pas. On marche dessus."},
	"graine": {"nom": "Graine géante", "cout": 2, "d": 1.9, "boite": Vector3(1.7, 0.36, 1.7), "h": 0.18, "aide": "Monte dessus : elle pousse d'un coup ! Sur la terre noire, elle devient immense."},
	"scarabee": {"nom": "Scarabée porteur", "cout": 2, "d": 1.8, "boite": Vector3(1.1, 0.86, 1.5), "h": 0.43, "aide": "Monte sur son dos : il marche tout droit et grimpe aux écorces."},
	"glacon": {"nom": "Glaçon", "cout": 1, "d": 1.45, "boite": Vector3(1.18, 1.2, 1.18), "h": 0.6, "radeau": true, "cale": 0.17, "aide": "Pousse-le : sur la glace, il file tout droit. Sur l'eau, il devient un radeau."},
	"traineau": {"nom": "Traîneau", "cout": 2, "d": 1.9, "boite": Vector3(1.05, 0.34, 2.1), "h": 0.17, "aide": "Monte dessus en haut d'une pente. Lancé très vite, il crève les murs de neige."},
	"chouette": {"nom": "Chouette des neiges", "cout": 2, "d": 1.5, "boite": Vector3(0.8, 0.8, 0.8), "h": 0.0, "aide": "Elle emporte tout droit la chose posée sous elle, ou Ougo pendu à sa liane."},
	"tortue": {"nom": "Tortue de basalte", "cout": 1, "d": 2.4, "boite": Vector3(1.9, 0.6, 1.9), "h": 0.3, "cale": 0.15, "lave": true, "aide": "Elle nage sur la lave. Elle dort, sauf si ça sent le piment !"},
	"piment": {"nom": "Piment boum", "cout": 1, "d": 1.3, "boite": Vector3(0.5, 0.62, 0.5), "h": 0.31, "aide": "Il sent bon. Près d'une flamme, il gonfle, puis il fait BOUM. Recule !"},
	"geyser": {"nom": "Geyser", "cout": 2, "d": 1.7, "boite": Vector3(1.0, 0.22, 1.0), "h": 0.11, "aide": "Il soulève très haut ce qui est posé dessus. Ougo a besoin d'une pierre sous les pieds."},
	"grillon": {"nom": "Grillon timide", "cout": 1, "d": 1.5, "boite": Vector3(0.5, 0.5, 0.5), "h": 0.25, "aide": "Il chante quand il se croit seul, et son chant fait danser le sable. Éloigne-toi !"},
	"os": {"nom": "Os-relais", "cout": 1, "d": 2.4, "boite": Vector3(0.9, 0.4, 3.6), "h": 0.2, "flotte": true, "cale": 0.25, "aide": "Le chant qui entre par un bout ressort par l'autre."},
	"coquille": {"nom": "Coquille-berceau", "cout": 1, "d": 1.5, "boite": Vector3(1.3, 1.0, 1.3), "h": 0.5, "aide": "Pose-la sur un grillon, ou blottis-toi dedans : personne ne sait que tu es là."},
	"eventail": {"nom": "Éventail de plumes", "cout": 1, "d": 1.6, "boite": Vector3(1.0, 1.3, 0.5), "h": 0.65, "aide": "Il souffle tout droit. Ce qui est léger s'envole, ce qui est lourd fait monter le vent."},
	"nuagedodu": {"nom": "Nuage dodu", "cout": 1, "d": 2.2, "boite": Vector3(2.2, 0.5, 2.2), "h": 0.25, "aide": "Il porte un ami. Tout seul, il s'ennuie et ne bouge pas. Donne-lui du vent !"},
	"oeufballon": {"nom": "Œuf-ballon", "cout": 1, "d": 1.5, "boite": Vector3(0.7, 0.9, 0.7), "h": 0.45, "aide": "Il se noue à ce qui est lourd, et le rend léger. Efface-le : tout redevient lourd."},
	"bulle": {"nom": "Bulle", "cout": 1, "d": 1.4, "aide": "Elle garde l'air : marche au fond ! Collée à une pierre noyée, elle la fait monter."},
	"crabe": {"nom": "Crabe de travers", "cout": 1, "d": 1.6, "boite": Vector3(1.15, 0.7, 0.95), "h": 0.35, "aide": "Chargé, il part à droite de ton regard, puis revient. Aucun courant ne le bouge."},
	"nautile": {"nom": "Nautile-voilier", "cout": 2, "d": 2.6, "boite": Vector3(1.5, 0.5, 2.3), "h": 0.08, "flotte": true, "cale": 0.02, "eau": true, "aide": "Un petit bateau vivant. Saute dedans et guide-le sur l'eau profonde."},
	"marcheur": {"nom": "Menhir marcheur", "cout": 2, "d": 1.9, "boite": Vector3(1.2, 2.7, 1.1), "h": 1.36, "aide": "Il pèse comme trois pierres. À chaque coup de tonnerre, il fait un pas droit devant lui."},
	"orage": {"nom": "Pierre d'orage", "cout": 1, "d": 1.45, "boite": Vector3(0.95, 0.95, 0.95), "h": 0.48, "aide": "L'éclair la remplit. Porte-la vite : elle réveille ce qu'elle touche."},
	"miroir": {"nom": "Galet-miroir", "cout": 1, "d": 1.5, "boite": Vector3(0.95, 1.7, 0.95), "h": 0.85, "aide": "Peint face à l'éclair, ou de dos, il le tourne à droite. Peint de côté, à gauche."},
	"ptero": {"nom": "Ptéroplume", "cout": 2, "d": 0.0, "aide": "Tiens-le et saute de haut pour planer."},
}
# Ce que la lave fait de chaque chose ; tout le reste coule. « Elle porte le basalte, brule les plantes, roussit les plumes. »
const LAVE := {"tortue": "flotte", "rondin": "brule", "filant": "brule", "graine": "brule", "champilampe": "brule", "glacon": "fond", "piment": "boum", "lianepont": "meche", "ptero": "roussit", "chouette": "refuse", "luciole": "", "grillon": "coule", "os": "brule", "coquille": "coule", "eventail": "coule", "nuagedodu": "fond", "oeufballon": "boum", "nautile": "coule", "crabe": "coule", "bulle": "boum", "marcheur": "coule", "orage": "coule", "miroir": "coule"}
