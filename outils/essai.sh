#!/bin/bash
# essai.sh 1 2 3 : lance chaque essai dans son propre jeu, six a la fois, sans fenetre (code 1 si un essai rate)
cd "$(dirname "$0")/../jeu"; mkdir -p ../outils/journaux; [ $# = 0 ] && set -- 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15
export GODOT=${GODOT:-../outils/godot/Godot_v4.8-stable_win64_console.exe} LIMITE=${LIMITE:-100}
printf '%s\n' "$@" | xargs -P ${ENSEMBLE:-6} -I{} sh -c 'timeout $LIMITE "$GODOT" --headless --audio-driver Dummy --xr-mode off --path . --fixed-fps 90 --quit-after 30000 res://tools/essai.tscn -- {} > ../outils/journaux/essai_{}.log 2>&1'
rate=0
for i in "$@"; do
	l=../outils/journaux/essai_$i.log; grep -E -A3 "^-- essai|   ok|ECHEC|SCRIPT ERROR|==|couleurs" $l | grep -vE "leaked|Orphan|^--$" | uniq | head -${LIGNES:-40}
	if ! grep -q "TOUT BON" $l || grep -q "SCRIPT ERROR" $l; then rate=1; echo "ESSAI $i RATE"; fi
done
[ $rate = 0 ] && echo "$# ESSAIS REUSSIS"; exit $rate
