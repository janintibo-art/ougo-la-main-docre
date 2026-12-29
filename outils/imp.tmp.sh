(cd jeu && timeout 200 ../outils/godot/Godot_v4.8-stable_win64_console.exe --headless --path . --import > ../outils/import.log 2>&1); grep -A2 "SCRIPT ERROR: Parse" outils/import.log | head -8
