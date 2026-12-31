#!/bin/bash
# lettres.sh NOM : au casque simule, de combien les lettres du menu changent quand la tete bouge a peine (plus petit : plus stable). Image : outils/journaux/lettres_NOM.png
cd "$(dirname "$0")/.."; NOM=${1:-ici} FINESSE=${FINESSE:-1} timeout 70 outils/godot/Godot_v4.8-stable_win64_console.exe --path jeu --xr-mode off --rendering-method mobile --windowed --resolution 1200x1200 --position 40,40 --audio-driver Dummy res://tools/lettres.tscn -- faux_casque 2>&1 | grep -E -A2 "LETTRES|SCRIPT ERROR|SHADER ERROR|Parse|^ecran" | grep -vE "WARNING|cleanup|^--"
