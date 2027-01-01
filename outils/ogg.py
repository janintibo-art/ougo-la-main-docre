# blender -b --factory-startup -P ogg.py -- <dossier des wav> <dossier des ogg> : allege les longs morceaux (Blender sait ecrire l'ogg)
import aud, glob, os, sys
a, b = sys.argv[-2:]
for f in sorted(glob.glob(a + '/*.wav')): aud.Sound(f).write(f'{b}/{os.path.basename(f)[:-4]}.ogg', 32000, aud.CHANNELS_STEREO, aud.FORMAT_S16, aud.CONTAINER_OGG, aud.CODEC_VORBIS, 96000, 1024)
print('OGG', len(glob.glob(b + '/*.ogg')))
