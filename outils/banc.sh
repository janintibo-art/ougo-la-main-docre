#!/bin/bash
# [FINESSE=0|1] banc.sh [mobile] [terres...] : mesure chaque point de vue a la taille d'un casque (mobile = le rendu du Quest ; 0 = Quest 2, 1 = Quest 3)
cd "$(dirname "$0")/../jeu"; R=forward_plus; [ "$1" = mobile ] && { R=mobile; shift; }
timeout 100 ../outils/godot/Godot_v4.8-stable_win64_console.exe --path . --xr-mode off --windowed --resolution 640x360 --position 40,40 --audio-driver Dummy --rendering-method $R --quit-after 6000 res://tools/banc.tscn -- "$@" > ../outils/banc.log 2>&1
grep -E -A2 "BANC|SCRIPT ERROR|SHADER ERROR" ../outils/banc.log | grep -vE "^--|^ERROR: . resources|^   at: clear"
