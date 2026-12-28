#!/bin/bash
# importe le projet et montre les erreurs de script (code 1 s'il y en a). GODOT=... pour un autre moteur
cd "$(dirname "$0")/../jeu"; G=${GODOT:-../outils/godot/Godot_v4.8-stable_win64_console.exe}
timeout ${LIMITE:-60} "$G" --headless --path . --import > ../outils/import.log 2>&1 || { echo "ECHEC : l'import a fini avec le code $?"; tail -20 ../outils/import.log; exit 1; }
if grep -qE "SCRIPT ERROR|SHADER ERROR" ../outils/import.log; then grep -E -A1 "SCRIPT ERROR|SHADER ERROR" ../outils/import.log | sort -u | head -${1:-30}; exit 1; fi
