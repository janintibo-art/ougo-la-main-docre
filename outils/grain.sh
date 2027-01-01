#!/bin/bash
# [FINESSE=1] grain.sh : le decor grouille-t-il ? Plus les chiffres sont petits, plus l'image est calme
cd "$(dirname "$0")/../jeu"; timeout 100 ../outils/godot/Godot_v4.8-stable_win64_console.exe --path . --xr-mode off --windowed --resolution 640x360 --position 40,40 --audio-driver Dummy --rendering-method mobile res://tools/grain.tscn 2>&1 | grep -E -A2 "GRAIN|SCRIPT ERROR|SHADER ERROR"
