#!/bin/bash
# importe le projet et montre les erreurs de script
cd "$(dirname "$0")/../jeu"; G=../outils/godot/Godot_v4.8-stable_win64_console.exe
timeout 60 $G --headless --path . --import > ../outils/import.log 2>&1
grep -E -A1 "SCRIPT ERROR|SHADER ERROR" ../outils/import.log | sort -u | head -${1:-30}
