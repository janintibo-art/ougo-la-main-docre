#!/bin/bash
# regard.sh : cherche dans tous les lieux ou la vue est mal placee, sur PC (pc_) et au casque (vr_). regard.sh vallee foret : seulement ceux-la
cd "$(dirname "$0")/../jeu"; J=../outils/journaux/regard; mkdir -p $J; rm -f $J/*.log; [ $# = 0 ] && set -- $(cd scripts/regions; ls *.gd | sed 's/\.gd//')
export J GODOT=${GODOT:-../outils/godot/Godot_v4.8-stable_win64_console.exe}
for l in "$@"; do echo "pc_$l -"; echo "vr_$l faux_casque"; done | xargs -P ${ENSEMBLE:-8} -n 2 sh -c 'n=${0#??_}; f=$1; [ "$f" = - ] && f=""; timeout ${LIMITE:-110} "$GODOT" --headless --audio-driver Dummy --xr-mode off --path . res://tools/regard.tscn -- $n $f > $J/$0.log 2>&1'
for f in $J/*.log; do grep -HE "REGARD|SCRIPT ERROR" $f || echo "$f SANS RESULTAT"; done | sed 's/.*regard\///; s/\.log:REGARD [a-z]*//'
