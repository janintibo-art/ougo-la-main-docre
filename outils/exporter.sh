#!/bin/bash
# fabrique les deux .exe et la liste des licences. Le numero de version vient de jeu/project.godot
cd "$(dirname "$0")/../jeu"; G=${GODOT:-../outils/godot/Godot_v4.8-stable_win64_console.exe}; mkdir -p ../livraison ../outils/journaux
V=$(sed -n 's/^config\/version="\([0-9.]*\)".*/\1/p' project.godot); [ -n "$V" ] || { echo "ECHEC : config/version absente ou refusee dans project.godot (chiffres et points seulement, comme 0.2.0)"; exit 1; }
sed -i -E "s/^application\/(file|product)_version=\"[0-9.]*\"/application\/\1_version=\"$V.0\"/" export_presets.cfg
timeout 60 "$G" --headless --xr-mode off --path . --quit-after 300 -s res://tools/licences.gd > ../outils/journaux/licences.log 2>&1 && grep -q "^LICENCES" ../outils/journaux/licences.log || { echo "ECHEC des licences"; tail ../outils/journaux/licences.log; exit 1; }
for p in PC VR; do
	l=../outils/journaux/export_$p.log; rm -f ../livraison/OUGO-$p.exe
	timeout ${LIMITE:-100} "$G" --headless --path . --export-release $p ../livraison/OUGO-$p.exe > $l 2>&1; c=$?
	grep -E "ERROR|WARN" $l | head -5
	if [ $c != 0 ] || [ "$(stat -c %s ../livraison/OUGO-$p.exe 2>/dev/null || echo 0)" -lt 100000000 ]; then echo "ECHEC de l'export $p, code $c"; tail -15 $l; exit 1; fi
done
echo "VERSION $V"; ls -la ../livraison
