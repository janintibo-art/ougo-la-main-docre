#!/bin/bash
cd "$(dirname "$0")/../jeu"; timeout 80 ../outils/godot/Godot_v4.8-stable_win64_console.exe --path . --xr-mode off --fixed-fps 90 --windowed --resolution 1200x1200 --position 40,40 --quit-after 5000 res://tools/simul_vr.tscn -- faux_casque > ../outils/journaux/vr.log 2>&1
grep -E -A3 "ok  |ECHEC|SCRIPT|==" ../outils/journaux/vr.log | grep -E "ok  |ECHEC|SCRIPT|==|gd:"
