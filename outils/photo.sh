#!/bin/bash
cd "$(dirname "$0")/../jeu"; timeout 80 ../outils/godot/Godot_v4.8-stable_win64_console.exe --rendering-method ${RENDU:-forward_plus} --path . --xr-mode off --fixed-fps 30 --windowed --resolution 1600x900 --position 40,40 --quit-after 4000 res://tools/photo.tscn -- "$@" > ../outils/photo.log 2>&1
grep -E -A2 "SCRIPT ERROR|SHADER ERROR|PHOTO|FPS" ../outils/photo.log | sort | uniq -c | sort -rn | head -40
