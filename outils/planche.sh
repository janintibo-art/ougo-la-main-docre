#!/bin/bash
# planche.sh sortie colonnes largeur noms...
C="$(cygpath -m "$(cd "$(dirname "$0")/../captures" && pwd)")"; s=$1; c=$2; l=$3; shift 3; f=(); for n in "$@"; do f+=("$C/$n.jpg"); done
"/c/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --factory-startup -P "$(cygpath -m "$(dirname "$0")/planche.py")" -- "$C/$s.jpg" $c $l "${f[@]}" 2>&1 | grep -iE "error|line" 
