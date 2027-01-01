#!/bin/bash
# regard_photos.sh lieu:x:z:direction ... : ce que voit la camera du PC depuis ces endroits, en une planche (captures/regard.jpg). RENDU=mobile FINESSE=1 : l'image du casque
cd "$(dirname "$0")/../jeu"; rm -f ../captures/regard_*.jpg
timeout ${LIMITE:-110} "${GODOT:-../outils/godot/Godot_v4.8-stable_win64_console.exe}" --path . --xr-mode off --rendering-method ${RENDU:-forward_plus} --audio-driver Dummy --windowed --resolution 960x540 res://tools/regard.tscn -- "$@" 2>&1 | grep -A3 "SCRIPT ERROR\|SHADER ERROR"
"/c/Program Files/Blender Foundation/Blender 5.3/5.3/python/bin/python.exe" -X utf8 -I -c "
import OpenImageIO as o,numpy as np,sys
L=[o.ImageBuf('../captures/regard_%s_%s_%s.jpg'%tuple(a.split(':')[:3])).get_pixels(o.FLOAT)[::2,::2,:3] for a in sys.argv[1:]]
while len(L)%4: L.append(L[0]*0)
a=np.concatenate([np.concatenate(L[i:i+4],1) for i in range(0,len(L),4)],0).copy(); b=o.ImageBuf(o.ImageSpec(a.shape[1],a.shape[0],3,o.UINT8)); b.set_pixels(o.ROI(),a); b.write('../captures/regard.jpg')" "$@"; rm -f ../captures/regard_*.jpg
