#!/bin/bash
# [FINESSE=0|1] mesure.sh : memoire, cout des recherches d'Ougo et chargements, avec le rendu du Quest
cd "$(dirname "$0")/../jeu"
timeout 170 ../outils/godot/Godot_v4.8-stable_win64_console.exe --path . --xr-mode off --windowed --resolution 640x360 --position 40,40 --audio-driver Dummy --rendering-method mobile res://tools/mesure.tscn > ../outils/journaux/mesure.txt 2>&1
grep -E -A2 "MESURE|SCRIPT ERROR|SHADER ERROR" ../outils/journaux/mesure.txt | grep -vE "^--|^ERROR|^   at: (unref|clear)"
