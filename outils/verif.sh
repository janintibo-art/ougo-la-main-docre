#!/bin/bash
# importe le projet et montre les erreurs de script (code 1 s'il y en a). GODOT=... pour un autre moteur
cd "$(dirname "$0")/../jeu"; G=${GODOT:-../outils/godot/Godot_v4.8-stable_win64_console.exe}
timeout ${LIMITE:-60} "$G" --headless --path . --import > ../outils/import.log 2>&1 || { echo "ECHEC : l'import a fini avec le code $?"; tail -20 ../outils/import.log; exit 1; }
if grep -qE "SCRIPT ERROR|SHADER ERROR" ../outils/import.log; then grep -E -A1 "SCRIPT ERROR|SHADER ERROR" ../outils/import.log | sort -u | head -${1:-30}; exit 1; fi
# un son absent ou refuse ne fait pas d'erreur dans le jeu : il manque, c'est tout. On compare donc les noms aux fichiers importes
rate=0
for s in $(grep -rohE 'Sons\.jouer\([^,)]*' scripts | grep -oE '"[a-z_]+"' | tr -d '"' | sort -u) $(grep -rohE 'Sons\.musique\("[a-z_]+|"musique": "[a-z_]+' scripts | grep -oE '[a-z_]+$' | sed 's/^/m_/' | sort -u); do
	ls .godot/imported/$s.wav-*.sample > /dev/null 2>&1 || ls .godot/imported/$s.ogg-*.oggvorbisstr > /dev/null 2>&1 || { echo "SON ABSENT : $s"; rate=1; }
done
# « if a: if b: x » puis « else: » a la ligne : GDScript donne le else au second if, sans prevenir
for f in $(find scripts tools -name '*.gd'); do awk '{ match($0, /^\t*/); n = RLENGTH; s = substr($0, n + 1) } s ~ /^(else:|elif )/ && av[n] ~ /(^|; ?)(if|elif) .*[:;] ?(if|for|while) .*:/ { print "SINON MAL PLACE : " FILENAME ":" NR; r = 1 } s != "" { av[n] = s } END { exit r }' $f || rate=1; done
exit $rate
