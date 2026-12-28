#!/bin/bash
# joue avec un casque simule (code 1 si un controle rate). simul_vr.sh sans_fenetre : sans photo, pour un PC sans ecran. PARTIE=volcan : seulement la derniere terre
cd "$(dirname "$0")/../jeu"; mkdir -p ../outils/journaux; G=${GODOT:-../outils/godot/Godot_v4.8-stable_win64_console.exe}; l=../outils/journaux/vr$SUITE.log
F="--windowed --resolution 1200x1200 --position 40,40"; [ "$1" = sans_fenetre ] && F="--headless --audio-driver Dummy"
rm -f $l; timeout ${LIMITE:-120} "$G" --path . --xr-mode off --rendering-method ${RENDU:-forward_plus} --fixed-fps 90 $F --quit-after 16000 res://tools/simul_vr.tscn -- faux_casque $PARTIE > $l 2>&1
grep -E -A3 "ok  |ECHEC|SCRIPT|SHADER|==" $l | grep -E "ok  |ECHEC|SCRIPT|SHADER|==|gd:"
grep -q "TOUT BON" $l && ! grep -qE "SCRIPT ERROR|SHADER ERROR" $l
