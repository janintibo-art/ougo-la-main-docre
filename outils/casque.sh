#!/bin/bash
# casque.sh [journal] : installe outils/journaux/mesure.apk sur le Quest branche, le tient allume sans qu'on le porte, lance la mesure, puis remet son capteur de presence comme avant.
# A ne lancer qu'avec l'accord de la personne a qui est le casque. L'application de mesure reste installee : adb uninstall com.ougo.mesure
cd "$(dirname "$0")/.."; A="$PWD/outils/quest/sdk/platform-tools/adb.exe"; export MSYS_NO_PATHCONV=1; L="outils/journaux/${1:-casque}.txt"; rm -f "$L"
remettre() { "$A" shell 'am force-stop com.ougo.mesure; am broadcast -a com.oculus.vrpowermanager.automation_disable' > /dev/null 2>&1; }
trap remettre EXIT
"$A" install -r "$(cygpath -m "$PWD/outils/journaux/mesure.apk")" 2>&1 | tail -1
if [ -n "$ATTENTE" ]; then # le casque dort tranquillement ; des que la personne l'a mis et a valide sa zone de jeu, on part
	for i in $(seq 1 $ATTENTE); do E=$("$A" shell 'dumpsys power | grep mWakefulness=; dumpsys activity activities | grep -m1 topResumedActivity' 2>/dev/null)
		if echo "$E" | grep -q Awake && ! echo "$E" | grep -qi guardian; then n=$((n+1)); else n=0; fi; [ $n -ge 2 ] && break; sleep 4; done; [ ${n:-0} -ge 2 ] || { echo "PERSONNE : le casque n'a pas ete mis"; exit 1; }
fi
"$A" shell 'am broadcast -a com.oculus.vrpowermanager.prox_close; input keyevent KEYCODE_WAKEUP' > /dev/null; sleep 5; "$A" shell 'dumpsys power | grep mWakefulness='
"$A" logcat -G 16M; parti=
for i in $(seq 1 ${PATIENCE:-5}); do # tant que le casque attend qu'on valide la zone de jeu, le lancement est refuse : on recommence, sans contourner cette protection
	"$A" logcat -c; "$A" shell 'am start -n com.ougo.mesure/com.godot.game.GodotAppLauncher' > /dev/null
	for q in 1 2 3 4; do sleep 4; "$A" logcat -d 2>/dev/null | grep -aq "MESURE" && parti=1 && break; done; [ -n "$parti" ] && break
done
[ -n "$parti" ] || { echo "ECHEC : le jeu ne demarre pas (zone de jeu a valider dans le casque ?)"; exit 1; }
for i in $(seq 1 ${TOURS:-250}); do "$A" logcat -d > "$L" 2>/dev/null; grep -q "MESURE FINIE" "$L" && break; sleep 3; done
grep -aE "MESURE|SCRIPT ERROR|SHADER ERROR" "$L" | grep -v debut | sed -E 's/^.*(MESURE|SCRIPT|SHADER)/\1/' | cut -c1-${LARGE:-130}
