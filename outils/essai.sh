#!/bin/bash
# essai.sh 1 2 3 : lance chaque essai dans son propre jeu, six a la fois, sans fenetre (code 1 si un essai rate)
cd "$(dirname "$0")/../jeu"; export J=../outils/journaux${SUITE:+/$SUITE}; mkdir -p $J; [ $# = 0 ] && set -- $(grep -oE '^func e[0-9]+' tools/essai.gd | grep -oE '[0-9]+')   # sans numero : tous ceux du fichier
[ $# = 0 ] && { echo "ECHEC : aucun essai trouve"; exit 1; }
rm -f $J/essai_*.log   # SUITE=nom : journaux a part, pour lancer deux series en meme temps
export GODOT=${GODOT:-../outils/godot/Godot_v4.8-stable_win64_console.exe} LIMITE=${LIMITE:-100}
printf '%s\n' "$@" | xargs -P ${ENSEMBLE:-6} -I{} sh -c 'timeout $LIMITE "$GODOT" --headless --audio-driver Dummy --xr-mode off --path . --fixed-fps ${HZ:-90} --quit-after 30000 res://tools/essai.tscn -- {} > $J/essai_{}.log 2>&1'
rate=0
for i in "$@"; do
	l=$J/essai_$i.log; grep -E -A3 "^-- essai|   ok|ECHEC|SCRIPT ERROR|SHADER ERROR|==|couleurs" $l | grep -vE "leaked|Orphan|^--$" | uniq | head -${LIGNES:-40}
	if ! grep -q "TOUT BON" $l || grep -qE "SCRIPT ERROR|SHADER ERROR" $l; then rate=1; echo "ESSAI $i RATE"; fi
done
[ $rate = 0 ] && echo "$# ESSAIS REUSSIS"; exit $rate
