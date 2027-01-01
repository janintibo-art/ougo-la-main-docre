#!/bin/bash
# cuire.sh [noms] : fabrique le relief et la carte de chaque terre, toutes en meme temps
cd "$(dirname "$0")/../jeu"; G=${GODOT:-../outils/godot/Godot_v4.8-stable_win64_console.exe}; mkdir -p ../outils/journaux; [ $# = 0 ] && set -- vallee grotte marais ventre foret arbre toundra glacier volcan panier desert crane falaises nid archipel nacre plateau tonnerre coeur blanche glissade
for n in "$@"; do timeout 60 "$G" --headless --audio-driver Dummy --xr-mode off --path . --quit-after 20 res://tools/cuire.tscn -- $n > ../outils/journaux/cuire_$n.log 2>&1 & done; wait
rate=0; for n in "$@"; do grep -E "CUIT|SCRIPT ERROR" ../outils/journaux/cuire_$n.log || rate=1; done; exit $rate
