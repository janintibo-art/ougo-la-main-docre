#!/bin/bash
# quest.sh : fabrique livraison/OUGO-Quest.apk, pour Quest 2 et Quest 3 sans PC
# Il travaille dans une copie (outils/quest/projet) : le jeu PC garde un seul fichier et ses propres reglages.
# Il faut dans outils/quest : sdk (Android 36, build-tools 36.1.0), gradle (cache), addons (godotopenxrvendors 5.x) ; et les gabarits Android de Godot 4.8.
# Cle : OUGO_CLE, OUGO_CLE_NOM, OUGO_CLE_MDP ; sinon la cle d'essai Android de ce PC.
# MESURE=1 : fabrique a la place outils/journaux/mesure.apk, une application d'essai a part (com.ougo.mesure), qui mesure la vitesse dans un vrai casque (voir casque.gd)
cd "$(dirname "$0")/.."; R="$PWD"; SORTIE="$R/livraison/OUGO-Quest.apk"; [ -n "$MESURE" ] && SORTIE="$R/outils/journaux/mesure.apk"; Q="$R/outils/quest"; P="$Q/projet"; W="$(cygpath -m "$Q" 2>/dev/null || echo "$Q")"; mkdir -p "$P" livraison outils/journaux
G="${GODOT:-$R/outils/godot/Godot_v4.8-stable_win64_console.exe}"; GAB="${GABARITS:-$R/outils/godot/editor_data/export_templates/4.8.stable}"; L="$R/outils/journaux/quest.log"
V=$(sed -n 's/^config\/version="\([0-9.]*\)".*/\1/p' jeu/project.godot); IFS=. read -r a b c <<< "$V"; CODE=$((a * 10000 + b * 100 + c)); [ -n "$V" ] || { echo "ECHEC : version absente"; exit 1; }
export JAVA_HOME="${JAVA_HOME:-C:/Program Files/Android/Android Studio/jbr}" ANDROID_HOME="${SDK:-$W/sdk}" GRADLE_USER_HOME="$W/gradle" ANDROID_USER_HOME="$W/gradle/android" GRADLE_OPTS="-Dorg.gradle.daemon=false"
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="${OUGO_CLE:-$(cygpath -m ~/.android/debug.keystore 2>/dev/null)}" GODOT_ANDROID_KEYSTORE_RELEASE_USER="${OUGO_CLE_NOM:-androiddebugkey}" GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="${OUGO_CLE_MDP:-android}"
[ -f "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" ] || { echo "ECHEC : cle de signature absente"; exit 1; }
for k in PATH USER PASSWORD; do v=GODOT_ANDROID_KEYSTORE_RELEASE_$k; export GODOT_ANDROID_KEYSTORE_DEBUG_$k="${!v}"; done
E="${REGLAGES_EDITEUR:-$R/outils/godot/editor_data/editor_settings-4.8.tres}"   # le moteur du projet doit savoir ou sont Java et Android
sed -i -E '/^export\/android\/(java|android)_sdk_path/d' "$E"; printf 'export/android/java_sdk_path = "%s"\nexport/android/android_sdk_path = "%s"\n' "$JAVA_HOME" "$ANDROID_HOME" >> "$E"
# 1. la copie : sources a jour, cache d'import garde
for d in images modeles mondes scripts shaders sons; do rm -rf "$P/$d"; cp -r "jeu/$d" "$P/$d"; done; cp jeu/*.tscn jeu/*.tres jeu/project.godot "$P/"; rm -rf "$P/addons"; cp -r "$Q/addons" "$P/addons"; cp outils/quest_export.cfg "$P/export_presets.cfg"
# 2. ses reglages : rendu mobile, textures pour Android, casque toujours allume
sed -i -E 's/^renderer\/rendering_method=.*/renderer\/rendering_method="mobile"/; s/^textures\/vram_compression\/import_etc2_astc=.*/textures\/vram_compression\/import_etc2_astc=true/; s/^openxr\/enabled=.*/openxr\/enabled=true/; s/"Forward Plus"/"Mobile"/; s/^renderer\/rendering_method="mobile"/&\nvrs\/mode=2/; s/^openxr\/startup_alert=false/openxr\/startup_alert=false\nopenxr\/extensions\/meta\/dynamic_resolution=false\nopenxr\/foveation_level=1\nopenxr\/foveation_dynamic=false\nopenxr\/foveation_with_subsampled_images=false\nopenxr\/foveation_eye_tracked=false/' "$P/project.godot"
sed -i -E "s/^version\/code=.*/version\/code=$CODE/; s/^version\/name=.*/version\/name=\"$V\"/" "$P/export_presets.cfg"
if [ -n "$MESURE" ]; then mkdir -p "$P/tools"; cp jeu/tools/casque.gd jeu/tools/casque.tscn "$P/tools/"; [ "$MESURE" = jeu ] || sed -i 's|^run/main_scene=.*|run/main_scene="res://tools/casque.tscn"|' "$P/project.godot";   # MESURE=jeu : le vrai jeu, a essayer a cote de celui deja installe
	 sed -i 's|^package/unique_name=.*|package/unique_name="com.ougo.mesure"|; s|^package/name=.*|package/name="OUGO mesure"|' "$P/export_presets.cfg"; else rm -rf "$P/tools"; fi
# 3. le projet Android de Godot
if [ "$(cat "$P/android/.build_version" 2>/dev/null)" != "4.8.stable" ]; then rm -rf "$P/android"; mkdir -p "$P/android/build"; unzip -q "$GAB/android_source.zip" -d "$P/android/build" || exit 1; echo -n "4.8.stable" > "$P/android/.build_version"; touch "$P/android/build/.gdignore"; fi
cp outils/quest_icones.gd "$P/"; (cd "$P"; timeout 60 "$G" --headless --xr-mode off --path . -s res://quest_icones.gd 2>&1 | grep -q ICONES) || { echo "ECHEC : icones"; exit 1; }; rm -f "$P/quest_icones.gd"
# 4. import, puis fabrication (une petite fenetre s'ouvre : les shaders sont prepares d'avance)
cd "$P"; for i in 1 2; do timeout ${LIMITE:-100} "$G" --headless --xr-mode off --path . --import > "$L" 2>&1; done; if grep -E "SCRIPT ERROR|SHADER ERROR" -A2 "$L" | head -12 | grep .; then echo "ECHEC de l'import"; exit 1; fi
rm -f "$SORTIE"; timeout ${LIMITE_QUEST:-900} "$G" ${FENETRE---xr-mode off --audio-driver Dummy --windowed --resolution 640x360} --path . --export-release Quest "$(cygpath -m "$SORTIE" 2>/dev/null || echo "$SORTIE")" >> "$L" 2>&1; C=$?
if [ ! -s "$SORTIE" ]; then echo "ECHEC de l'APK, code $C"; grep -E "ERROR|FAILED|error:|What went wrong" -A3 "$L" | head -40; exit 1; fi
if [ $C != 0 ] || grep -E "SCRIPT ERROR|SHADER ERROR" -A2 "$L" | head -12 | grep .; then echo "ECHEC : l'APK est fait, mais avec des erreurs (code $C)"; rm -f "$SORTIE"; exit 1; fi
echo "VERSION $V, code $CODE"; ls -la "$SORTIE"
