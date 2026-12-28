#!/bin/bash
# fabrique les deux .exe puis les essaie
cd "$(dirname "$0")/../jeu"; G=../outils/godot/Godot_v4.8-stable_win64_console.exe; mkdir -p ../livraison
for p in PC VR; do timeout 100 $G --headless --path . --export-release $p ../livraison/OUGO-$p.exe > ../outils/journaux/export_$p.log 2>&1; grep -E "ERROR|WARN" ../outils/journaux/export_$p.log | head -5; done
ls -la ../livraison
