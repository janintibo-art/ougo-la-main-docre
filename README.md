# OUGO, la Main d'Ocre

Jeu d'aventure et d'énigmes pour PC Windows et PC VR. Ougo est un petit homme préhistorique. Sa main rouge se souvient de tout ce qu'elle touche, et il peut repeindre ces choses où il veut. Il en a besoin : le Blanc efface les couleurs du monde.

![Le village](captures/village.jpg)

| | |
|---|---|
| ![La rivière](captures/riviere.jpg) | ![Le Blanc](captures/blanc.jpg) |
| ![Les Griffouilles](captures/camp.jpg) | ![La grotte](captures/g_entree.jpg) |

## Version 0.1.0

- Une première région, la Vallée des Fougères : dix énigmes et des perles d'ambre à trouver.
- La Grotte des Premières Mains, avec son gardien, l'Auroch Blanc.
- Huit empreintes : bloc, rondin, tambour bondissant, feu de camp, champilampe, Raptounet, Mammouton, Ptéroplume.
- Une liane pour tirer les choses, ou pour se laisser emmener.
- Deux vues en VR : le monde comme une maquette, ou dans la peau d'Ougo.

La suite est décrite dans [le plan du monde](docs/plan_du_monde.md).

Les fichiers `OUGO-PC.exe` et `OUGO-VR.exe` pèsent 116 Mo chacun, plus que la limite de GitHub pour un fichier de dépôt. Ils ne sont donc pas ici : voir « Fabriquer le jeu ». Le mode VR a été essayé avec un casque simulé, pas encore avec un vrai casque.

## Commandes

| Action | Clavier et souris | Manette | VR |
|---|---|---|---|
| Marcher | ZQSD ou flèches | stick gauche | stick gauche |
| Tourner | souris | stick droit | stick droit, par crans |
| Sauter | Espace | A | A |
| Toucher, parler, ouvrir | E | X | B |
| Peindre | clic gauche | Y | gâchette droite, à l'endroit visé |
| Changer d'empreinte | molette, ou Tab | LB et RB | stick droit haut et bas, ou X |
| Liane | clic droit | RT | prise droite |
| Inverser la liane | F | LT | prise gauche |
| Tout effacer | R | B | gâchette gauche |
| Changer de vue | | | Y |
| Carte | M | Back | menu pause |
| Pause | Échap | Start | bouton menu |

## Fabriquer le jeu

Il faut Godot 4.8 avec ses modèles d'export Windows, à placer dans `outils/godot`, et Blender 5.3 pour refaire les modèles.

- `outils/verif.sh` importe le projet et montre les erreurs.
- `outils/essai.sh` résout toutes les énigmes automatiquement, sans fenêtre.
- `outils/simul_vr.sh` joue avec un casque simulé.
- `outils/photo.sh village riviere` fait des captures.
- `outils/exporter.sh` fabrique `OUGO-PC.exe` et `OUGO-VR.exe`.
- `source_3d/modeles.py` fabrique tous les modèles, `outils/sons.py` tous les sons.

Personnages, modèles, musiques, textes et énigmes sont des créations originales.
