# Plan du monde d'Ougo

Le Blanc a effacé dix terres. Chaque terre retrouvée ajoute des couleurs, des habitants, des empreintes et un gardien à soigner. Avec la version 1.0.0, les dix terres sont là.

| Terre | Ambiance | Nouvelles empreintes (idées) | Énigmes de la terre | Gardien |
|---|---|---|---|---|
| 1. Vallée des Fougères (faite) | prairie ocre, rivière | bloc, rondin, tambour, feu, champilampe, Raptounet, Mammouton, Ptéroplume | poids, pont, rebond, vol plané | l'Auroch Blanc |
| 2. Marais aux Champilampes (faite) | soir turquoise, champignons lumineux | nénuphar filant, grenouille ressort, luciole | lumière, eau qui monte et descend, lancers | la Grande Salamandre |
| 3. Forêt des Arbres-Dragons (faite) | arbres géants, passerelles | liane-pont, scarabée porteur, graine qui pousse | hauteur, plantes qui grandissent | le Cerf aux Mille Bois |
| 4. Toundra des Mammoutons (faite) | neige bleue, aurores | glaçon, traîneau, chouette | glisse, vent, glace et feu, vol | le Mammouth Endormi |
| 5. Volcan Ronron (faite) | lave rose, vapeur | tortue de basalte, geyser, piment | chaleur, plates-formes, explosions | Ronron, le volcan-matou |
| 6. Désert des Os qui chantent (faite) | dunes, squelettes géants | grillon timide, os-relais, coquille-berceau | chant, silence, sable qui danse | la Reine Scorpion |
| 7. Falaises des Ptéroplumes (faite) | mer de nuages, nids | éventail de plumes, nuage dodu, œuf-ballon | vent, léger et lourd, vol | le Vieux Ptéro |
| 8. Archipel des Coquilles (faite) | lagon, fonds marins | bulle, crabe de travers, nautile-voilier | plongée, courants, lourd et flottant | la Baleine Pâle |
| 9. Plateau des Géants (faite) | menhirs, éclairs | menhir marcheur, pierre d'orage, galet-miroir | miroirs, électricité, poids lourds | les Trois Géants |
| 10. Le Cœur du Blanc (faite) | monde de papier | aucune, toutes servent | pointillés, plis, gomme, mélange de tout | le Blanc |

## Objectif de la version finale

- 10 terres reliées, chacune de 160 mètres de côté ou plus.
- 9 grottes à énigmes et une grotte finale.
- Environ 120 empreintes, dont les créatures.
- Plus de 100 énigmes, une cinquantaine de petites quêtes, des trésors cachés partout.

Ce sont des buts, pas des promesses de date. Chaque terre sera jouable avant de commencer la suivante.

## Ajouter une terre

1. Créer `jeu/scripts/regions/<nom>.gd` sur le modèle de `vallee.gd` : relief, chemins, décor, objets et énigmes.
2. Ajouter les nouvelles empreintes dans `jeu/scripts/empreintes.gd` et leurs modèles dans `source_3d/modeles.py`.
3. Ajouter le nom et ses couleurs de carte dans `jeu/tools/cuire.gd`, puis lancer `outils/cuire.sh <nom>`.
4. Ajouter un essai automatique par énigme dans `jeu/tools/essai.gd`.
