#!/bin/bash
# joue avec un casque simule (code 1 si un controle rate). simul_vr.sh sans_fenetre : sans photo, pour un PC sans ecran
cd "$(dirname "$0")/../jeu"; mkdir -p ../outils/journaux; G=${GODOT:-../outils/godot/Godot_v4.8-stable_win64_console.exe}; l=../outils/journaux/vr.log
F="--windowed --resolution 1200x1200 --position 40,40"; [ "$1" = sans_fenetre ] && F="--headless --audio-driver Dummy"
timeout ${LIMITE:-80} "$G" --path . --xr-mode off --fixed-fps 90 $F --quit-after 5000 res://tools/simul_vr.tscn -- faux_casque > $l 2>&1
grep -E -A3 "ok  |ECHEC|SCRIPT|==" $l | grep -E "ok  |ECHEC|SCRIPT|==|gd:"
grep -q "TOUT BON" $l && ! grep -q "SCRIPT ERROR" $l
