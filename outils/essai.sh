#!/bin/bash
# essai.sh 1 2 3 : lance chaque essai dans son propre jeu, six a la fois, sans fenetre
cd "$(dirname "$0")/../jeu"; mkdir -p ../outils/journaux; [ $# = 0 ] && set -- 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15
printf '%s\n' "$@" | xargs -P 6 -I{} sh -c 'timeout 100 ../outils/godot/Godot_v4.8-stable_win64_console.exe --headless --audio-driver Dummy --xr-mode off --path . --fixed-fps 90 --quit-after 30000 res://tools/essai.tscn -- {} > ../outils/journaux/essai_{}.log 2>&1'
for i in "$@"; do grep -E -A3 "^-- essai|   ok|ECHEC|SCRIPT ERROR|==|couleurs" ../outils/journaux/essai_$i.log | grep -vE "leaked|Orphan|^--$" | uniq | head -${LIGNES:-40}; done
