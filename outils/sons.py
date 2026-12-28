# Bruitages et musiques, fabriques par calcul (aucun enregistrement).
import numpy as np, wave, sys
D = sys.argv[-1]; SR = 32000; R = np.random.default_rng(1)
def ecrire(n, s, ste=False, gain=.8):
    s = np.asarray(s); m = np.abs(s).max(); s = s / m * gain if m > 0 else s
    w = wave.open(f'{D}/{n}.wav', 'wb'); w.setnchannels(2 if ste else 1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(s, -1, 1) * 32767).astype('<i2').tobytes()); w.close()
T = lambda d: np.arange(int(d * SR)) / SR
def ton(f0, f1, d, k=6, forme=1.0): t = T(d); f = f0 * (f1 / f0) ** (t / d); return np.sin(2 * np.pi * np.cumsum(f) / SR) ** 1 * np.exp(-k * t) * np.minimum(1, t * 300)
def bruit(d, k=8, a=.2): x = R.normal(size=int(d * SR)); y = np.zeros_like(x); z = 0
def filtre(x, fc): f = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / SR); return np.fft.irfft(f / (1 + (q / fc) ** 4), len(x))
def souffle(d, fc, k=8): t = T(d); return filtre(R.normal(size=len(t)), fc) * np.exp(-k * t) * np.minimum(1, t * 200)
def kalimba(f, d=1.6, v=1.0): t = T(d); return v * np.minimum(1, t * 400) * (np.sin(2 * np.pi * f * t) * np.exp(-3.2 * t) + .35 * np.sin(2 * np.pi * f * 2.0 * t) * np.exp(-6 * t) + .22 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-16 * t))
def flute(f, d, v=1.0): t = T(d); vib = 1 + .006 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t * 3); p = 2 * np.pi * np.cumsum(f * vib) / SR; e = np.minimum(1, t * 14) * np.minimum(1, (d - t) * 9); return v * e * (np.sin(p) + .25 * np.sin(2 * p) + .1 * np.sin(3 * p) + .05 * filtre(R.normal(size=len(t)), 3500))
def tamb(f=95, d=.5, v=1.0): t = T(d); return v * (np.sin(2 * np.pi * np.cumsum(f * (1 + 1.3 * np.exp(-28 * t))) / SR) * np.exp(-9 * t) + .25 * souffle(d, 1800, 40)[:len(t)])
def bois(f=820, v=1.0): t = T(.13); return v * (np.sin(2 * np.pi * f * t) + .5 * np.sin(2 * np.pi * f * 2.7 * t)) * np.exp(-42 * t)
def poser(b, s, t): i = int(t * SR); n = min(len(s), len(b) - i); b[i:i + n] += s[:n]; r = s[n:]; b[:len(r)] += r[:len(b)] if len(r) else 0   # la queue revient au debut : boucle sans couture
def suite(l, d): b = np.zeros(int(d * SR)); [poser(b, s, t) for t, s in l]; return b
F = lambda n: 440 * 2 ** ((n - 69) / 12)
ecrire('saut', ton(260, 620, .22, 9), gain=.45); ecrire('rebond', suite([(0, tamb(120, .5)), (.03, ton(180, 900, .4, 5) * .6)], .7), gain=.8)
ecrire('pas', souffle(.09, 900, 45) + tamb(140, .09, .3), gain=.35); ecrire('peindre', suite([(0, souffle(.32, 3200, 9) * .7), (.05, kalimba(F(72), .6)), (.13, kalimba(F(79), .7))], .9), gain=.7)
ecrire('memoriser', suite([(i * .09, kalimba(F(n), 1.2)) for i, n in enumerate((60, 64, 67, 72, 76))], 1.8), gain=.75); ecrire('effacer', suite([(0, souffle(.3, 2200, 8)), (.02, ton(700, 220, .3, 7))], .5), gain=.5)
ecrire('non', suite([(0, bois(300)), (.1, bois(240))], .3), gain=.5); ecrire('liane', ton(300, 1150, .2, 7) + souffle(.2, 5000, 20) * .5, gain=.5); ecrire('plouf', souffle(.7, 1300, 6) + ton(420, 90, .7, 7) * .5, gain=.7)
ecrire('aie', suite([(0, ton(520, 330, .16, 5)), (.13, ton(400, 210, .25, 7))], .45), gain=.6); ecrire('gagne', suite([(t, kalimba(F(n), 1.4)) for t, n in ((0, 67), (.12, 67), (.24, 67), (.36, 72), (.6, 71), (.75, 74), (.95, 79))] + [(0, tamb()), (.36, tamb()), (.95, tamb(80))], 2.6), gain=.85)
ecrire('resolu', suite([(i * .1, flute(F(n), .2)) for i, n in enumerate((67, 71, 74, 79))] + [(.4, kalimba(F(83)))], 1.9), gain=.7); ecrire('dalle', suite([(0, tamb(70, .35)), (.03, bois(420, .5))], .45), gain=.75)
ecrire('porte', suite([(i * .11, tamb(75 + i * 3, .3, .8)) for i in range(7)] + [(0, souffle(.9, 420, 2) * 1.4)], 1.3), gain=.8); ecrire('oeuf', suite([(0, bois(1300)), (.07, bois(900)), (.16, bois(1500)), (.2, kalimba(F(84), 1.0))], 1.3), gain=.7)
ecrire('ambre', suite([(0, kalimba(F(84), .7)), (.07, kalimba(F(91), .8))], .95), gain=.5); ecrire('feu', souffle(.8, 1100, 4) + souffle(.8, 300, 3) * 1.5, gain=.6); ecrire('casse', suite([(i * .05, tamb(60 + 25 * R.random(), .4)) for i in range(6)] + [(0, souffle(.9, 900, 5) * 1.5)], 1.2), gain=.9)
ecrire('croc', suite([(0, bois(700)), (.05, bois(520))], .2), gain=.55); ecrire('coup', tamb(150, .25) + 0, gain=.7); ecrire('pouf', souffle(.4, 1500, 9) + ton(500, 1200, .4, 9) * .4, gain=.6); ecrire('griffouille', suite([(i * .06, ton(600 + 260 * (i % 2), 420, .07, 9)) for i in range(5)], .4), gain=.45)
t = T(1.3); g = np.sin(2 * np.pi * np.cumsum(105 + 38 * np.sin(np.pi * t / 1.3) + 5 * np.sin(2 * np.pi * 21 * t)) / SR); ecrire('boss', np.tanh(filtre(np.sign(g) * .6 + g, 900) * 2) * np.sin(np.pi * t / 1.3) ** .6, gain=.75)
ecrire('charge', suite([(i * .1, tamb(65, .25)) for i in range(8)], 1.0), gain=.7); ecrire('mot', suite([(0, ton(260, 300, .07, 6)), (.08, ton(330, 250, .08, 6))], .2), gain=.3)
def morceau(nom, bpm, mesures, f):
    b = 60 / bpm; L = np.zeros(int(mesures * 4 * b * SR)); Q = L.copy(); f(L, Q, b); e = np.zeros_like(L)
    for d, g in ((.31, .28), (.47, .18)): e += np.roll(L + Q, int(d * SR)) * g
    ecrire(nom, np.stack([L + Q * .55 + e * .8, L * .8 + Q + np.roll(e, 400)], 1), True, .6)
P = [60, 62, 64, 67, 69]
def vallee(L, Q, b): # do pentatonique, percussions de bois et de peau
    acc = [(48, 60, 64, 67), (45, 60, 64, 69), (53, 60, 65, 69), (55, 59, 62, 67)]; mel = {4: [(0, 76, 1), (1, 79, .5), (1.5, 81, .5), (2, 79, 1), (3, 76, 1)], 5: [(0, 72, 1.5), (1.5, 74, .5), (2, 76, 2)], 6: [(0, 77, 1), (1, 76, .5), (1.5, 74, .5), (2, 72, 1), (3, 69, 1)], 7: [(0, 71, 1.5), (1.5, 72, .5), (2, 74, 2)]}
    for m in range(16):
        a = acc[m % 4]
        for q, n in enumerate((0, 2, 1, 3, 2, 1, 3, 2)):
            if (m * 8 + q) % 11 != 7: poser(L if q % 2 else Q, kalimba(F(a[n] + (12 if n else 0)), 1.5, .42), (m * 4 + q * .5) * b)
        for q in (0, 1.5, 2.5): poser(L, tamb(88, .5, .75), (m * 4 + q) * b)
        for q in range(8): poser(Q, bois(900 if q % 4 == 2 else 1250, .16 if q % 2 else .10), (m * 4 + q * .5 + (.06 if q % 2 else 0)) * b)
        poser(L, flute(F(a[0]), 3.6 * b, .16), m * 4 * b)
        if m >= 4:
            for t, n, d in mel[4 + m % 4]: poser(Q, flute(F(n + (0 if m < 12 or m % 4 != 2 else 12)), d * b * .95, .24), (m * 4 + t) * b)
morceau('m_vallee', 104, 16, vallee)
def grotte(L, Q, b):
    acc = [(45, 57, 60, 64), (43, 55, 59, 62), (41, 57, 60, 65), (40, 56, 59, 64)]
    for m in range(8):
        a = acc[m % 4]; poser(L, flute(F(a[0]), 4 * b, .3), m * 4 * b); poser(Q, flute(F(a[1] + 7), 4 * b, .1), m * 4 * b)
        for q, n in ((0, 1), (1.5, 3), (2, 2), (3.5, 3)): poser(Q if n == 3 else L, kalimba(F(a[n] + 12), 2.2, .4), (m * 4 + q) * b)
        poser(L, tamb(60, .8, .6), m * 4 * b); poser(Q, bois(1600, .15), (m * 4 + 2.75) * b)
morceau('m_grotte', 72, 8, grotte)
def boss(L, Q, b):
    r = [45, 45, 48, 43]
    for m in range(8):
        n = r[m % 4]
        for q in range(16): poser(L if q % 2 else Q, tamb(78 if q in (0, 3, 6, 10, 12) else 150, .35, .9 if q in (0, 3, 6, 10, 12) else .22), (m * 4 + q * .25) * b)
        for q in (0, .75, 1.5, 2.5, 3): poser(L, kalimba(F(n), .8, .7), (m * 4 + q) * b); poser(Q, kalimba(F(n + 12), .8, .3), (m * 4 + q) * b)
        for t, k in ((0, 24), (1.5, 27), (2, 26), (3, 22)) if m % 2 else ((0, 31), (1, 29), (2, 27), (3, 24)): poser(Q, flute(F(n + k), b * .8, .26), (m * 4 + t) * b)
morceau('m_boss', 138, 8, boss)
print('sons ok')
