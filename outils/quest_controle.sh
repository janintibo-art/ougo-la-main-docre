#!/bin/bash
# quest_controle.sh [fichier.apk] : verifie que l'APK est signe, aligne, declare pour Quest 2 et 3, au bon numero, et complet
# CLE=ougo : il doit porter la cle d'OUGO, reconnue a son empreinte publique ; les mises a jour gardent alors la partie
EMPREINTE=2556682667746bb6e5ebf343f504df1632458b7679c4bcee0cd8376a56f06a48
cd "$(dirname "$0")/.."; A="${1:-livraison/OUGO-Quest.apk}"; J=outils/journaux; mkdir -p $J; RATE=0
SDK="${SDK:-outils/quest/sdk}"; BT="$SDK/build-tools/36.1.0"; X=""; [ -f "$BT/aapt2.exe" ] && X=.exe
JV=java; [ -n "$JAVA_HOME" ] || { [ -d "C:/Program Files/Android/Android Studio/jbr" ] && JAVA_HOME="C:/Program Files/Android/Android Studio/jbr"; }; [ -n "$JAVA_HOME" ] && JV="$(cygpath "$JAVA_HOME" 2>/dev/null || echo "$JAVA_HOME")/bin/java"
bon() { if [ "$1" = 0 ]; then echo "  bon   $2"; else echo "  RATE  $2"; RATE=1; fi; }
contient() { grep -qE "$1" "$2"; bon $? "$3"; }
[ -s "$A" ] || { echo "ECHEC : $A absent"; exit 1; }
V=$(sed -n 's/^config\/version="\([0-9.]*\)".*/\1/p' jeu/project.godot); IFS=. read -r a b c <<< "$V"; CODE=$((a * 10000 + b * 100 + c))
"$JV" -jar "$BT/lib/apksigner.jar" verify --verbose --print-certs "$A" > $J/apk_signature.txt 2>&1; bon $? "signature valable"
contient "v2 scheme.*true|v3 scheme.*true" $J/apk_signature.txt "signature acceptee par le casque (v2 ou v3)"
if [ "$CLE" = ougo ]; then contient "certificate SHA-256 digest: $EMPREINTE" $J/apk_signature.txt "signe avec la cle d'OUGO"; fi
"$BT/zipalign$X" -c -P 16 4 "$A" > /dev/null; bon $? "fichier aligne"
"$BT/aapt2$X" dump badging "$A" > $J/apk_badge.txt 2>&1; "$BT/aapt2$X" dump xmltree --file AndroidManifest.xml "$A" > $J/apk_manifeste.txt 2>&1; unzip -l "$A" > $J/apk_liste.txt
contient "^package: name='com.ougo.maindocre' versionCode='$CODE' versionName='$V'" $J/apk_badge.txt "numero de version $V, code $CODE"
for q in quest2 quest3 quest3s; do contient "\"([a-z0-9]+\|)*$q[|\"]" $J/apk_manifeste.txt "casque declare : $q"; done
contient "com.oculus.intent.category.VR" $J/apk_manifeste.txt "application en realite virtuelle"
"$BT/aapt2$X" dump xmltree --file AndroidManifest.xml "$A" | tr '\n' ' ' | sed 's/E: /\n/g' > $J/apk_balises.txt   # une balise par ligne
contient "^uses-feature.*vr.headtracking.*required[^=]*=true" $J/apk_balises.txt "boutique Meta : casque obligatoire"
contient "^activity .*GodotApp\".*excludeFromRecents[^=]*=true" $J/apk_balises.txt "boutique Meta : absent des applications recentes"
if grep "uses-permission" $J/apk_badge.txt | grep -vq "org.khronos.openxr.permission"; then grep "uses-permission" $J/apk_badge.txt; bon 1 "aucune autorisation inutile"; else bon 0 "aucune autorisation inutile"; fi
for l in libgodot_android libopenxr_loader libgodotopenxrvendors; do contient "lib/arm64-v8a/$l.so" $J/apk_liste.txt "moteur : $l"; done
for m in jeu/mondes/*.res; do contient "assets/mondes/$(basename "$m")$" $J/apk_liste.txt "terre : $(basename "$m" .res)"; done
N=$(grep -c "shader_cache/.*\.vulkan\.cache" $J/apk_liste.txt); [ "$N" -ge 30 ]; bon $? "$N shaders prepares d'avance (30 au moins)"
S=$(stat -c %s "$A"); [ "$S" -gt 60000000 ] && [ "$S" -lt 250000000 ]; bon $? "taille : $((S / 1000000)) Mo"
if [ $RATE = 0 ]; then echo "APK TOUT BON version=$V code=$CODE"; else echo "ECHEC du controle de l'APK"; exit 1; fi
