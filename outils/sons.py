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
# terre 2 (a la suite, pour ne pas changer le hasard des sons d'avant)
def corne(): # grande coquille
    t = T(2.0); f = 98 * (1 + .06 * np.minimum(1, t * 5) - .03 * np.maximum(0, t - 1.4)); p = 2 * np.pi * np.cumsum(f * (1 + .004 * np.sin(2 * np.pi * 5 * t))) / SR; e = np.minimum(1, t * 7) * np.minimum(1, (2.0 - t) * 3)
    return e * np.tanh(1.6 * (np.sin(p) + .55 * np.sin(2 * p) + .35 * np.sin(3 * p) + .2 * np.sin(4 * p) + .1 * np.sin(5 * p))) + e * filtre(R.normal(size=len(t)), 700) * .5
def coa(f=150, d=.26, v=1.0): t = T(d); g = np.sin(2 * np.pi * np.cumsum(f * (1 + .5 * t / d)) / SR); return v * np.tanh(2 * g) * (.5 + .5 * np.sign(np.sin(2 * np.pi * 38 * t))) * np.sin(np.pi * t / d) ** .7
ecrire('corne', corne(), gain=.75); ecrire('croa', filtre(suite([(0, coa(150)), (.24, coa(185, .34))], .7), 2600), gain=.6)
t = T(3.0); ecrire('maree', filtre(R.normal(size=len(t)), 480) * np.sin(np.pi * t / 3.0) ** .8 * (1 + .35 * np.sin(2 * np.pi * 1.7 * t)) + .5 * filtre(R.normal(size=len(t)), 2600) * np.sin(np.pi * t / 3.0) ** 2 * .4, gain=.6)
ecrire('dormeur', suite([(0, ton(240, 640, .16, 9)), (.05, kalimba(F(79), .5, .5))], .6), gain=.45); ecrire('note', suite([(0, coa(196, .1, .25)), (0, flute(392, .5, .8)), (0, kalimba(392, .6, .5))], .75), gain=.65)
ecrire('lampe', suite([(i * .11, kalimba(F(n), 2.2)) for i, n in enumerate((55, 62, 67, 71, 74, 79, 83, 86))] + [(0, flute(F(43), 2.6, .7)), (.5, flute(F(74), 2.0, .35)), (.7, flute(F(79), 1.8, .3))], 3.4), gain=.85)
t = T(.6); ecrire('moustique', np.sign(np.sin(2 * np.pi * np.cumsum(560 + 90 * np.sin(2 * np.pi * 3 * t)) / SR)) * np.sin(np.pi * t / .6) * .5 + 0, gain=.22); ecrire('crache', suite([(0, souffle(.35, 900, 7)), (0, ton(150, 420, .3, 6))], .5), gain=.65)
def marais(L, Q, b): # valse de nuit : trois temps, kalimba, flute, grenouilles et grillons
    acc = [(45, 57, 64, 72), (41, 57, 65, 72), (48, 55, 64, 76), (43, 55, 62, 71)]; mel = [[(0, 76, 2), (2, 79, 1)], [(0, 81, 1.5), (1.5, 79, .5), (2, 77, 1)], [(0, 76, 3)], [(0, 74, 1), (1, 71, 1), (2, 74, 1)], [(0, 72, 2), (2, 76, 1)], [(0, 81, 1), (1, 84, 1), (2, 81, 1)], [(0, 79, 3)], [(0, 74, 1.5), (1.5, 76, .5), (2, 71, 1)]]
    for m in range(24):
        a = acc[m % 4]; o = m * 3
        for q, n in enumerate((0, 2, 3, 1, 3, 2)): poser(L if q % 2 else Q, kalimba(F(a[n] + (12 if n else 0)), 1.9, .38 if q else .55), (o + q * .5) * b)
        poser(L, flute(F(a[0]), 2.9 * b, .17), o * b); poser(Q, flute(F(a[1] + 12), 2.9 * b, .06), o * b); poser(L, tamb(70, .7, .5), o * b); poser(Q, tamb(120, .3, .18), (o + 2) * b)
        if m % 4 == 3: poser(Q, filtre(coa(120, .2), 1500) * .16, (o + 1) * b); poser(Q, filtre(coa(140, .22), 1500) * .13, (o + 1.5) * b)
        if m % 8 == 5: poser(L, filtre(coa(95, .3), 1200) * .15, (o + 2) * b)
        for q in range(6): poser(L if q % 2 else Q, np.sin(2 * np.pi * 4300 * T(.045)) * np.hanning(int(.045 * SR)) * .035, (o + q * .5 + .25) * b)
        if m >= 8:
            for t, n, d in mel[m % 8]: poser(Q, flute(F(n), d * b * .96, .23), (o + t) * b)
            if m >= 16:
                for t, n, d in mel[m % 8]: poser(L, kalimba(F(n + 12), 1.4, .16), (o + t + .02) * b)
morceau('m_marais', 96, 18, marais)
def ventre(L, Q, b):
    acc = [(40, 52, 59, 64), (36, 52, 60, 67), (45, 57, 60, 64), (47, 54, 59, 66)]
    for m in range(8):
        a = acc[m % 4]; o = m * 4; poser(L, flute(F(a[0]), 4 * b, .3), o * b); poser(Q, flute(F(a[2]), 4 * b, .09), o * b); poser(L, tamb(52, 1.0, .6), o * b)
        for q, n, k in ((0, 1, 12), (1, 3, 12), (1.75, 2, 24), (2.5, 3, 24), (3.25, 1, 24)): poser(Q if k > 12 else L, kalimba(F(a[n] + k), 2.6, .34), (o + q) * b)
        for q in (.6, 2.1, 3.4): poser(L if q > 2 else Q, ton(900 + 160 * (m % 3), 1500, .09, 20) * .16, (o + q) * b)   # gouttes
morceau('m_ventre', 66, 8, ventre)
# terre 3 : la foret (bois frappe, flutes creuses) et le coeur de l'Arbre-Mere (un battement lent)
def marimba(f, v=1.0, d=.9): t = T(d); return v * np.minimum(1, t * 700) * (np.sin(2 * np.pi * f * t) * np.exp(-6.5 * t) + .34 * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-19 * t) + .10 * np.sin(2 * np.pi * f * 9.1 * t) * np.exp(-45 * t))
def voix(f, d, v=1.0): # un choeur tres doux
    t = T(d); e = np.minimum(1, t / (d * .3)) * np.minimum(1, (d - t) / (d * .3)); s = 0
    for k, dec in enumerate((-.004, .0, .005)):
        p = 2 * np.pi * np.cumsum(f * (1 + dec + .004 * np.sin(2 * np.pi * (4.1 + k * .5) * t + k * 2))) / SR; s = s + np.sin(p) + .42 * np.sin(2 * p) + .20 * np.sin(3 * p) + .07 * np.sin(4 * p)
    return v * e * s / 3
t = T(1.5); f = 170 + 230 * np.sin(np.pi * np.minimum(1, t / 1.15)) ** 1.4 + 6 * np.sin(2 * np.pi * 23 * t); p = 2 * np.pi * np.cumsum(f) / SR
ecrire('cerf', filtre(np.tanh(1.8 * (np.sin(p) + .6 * np.sin(2 * p) + .4 * np.sin(3 * p) + .25 * np.sin(5 * p))) + .25 * R.normal(size=len(t)), 1900) * np.sin(np.pi * t / 1.5) ** .5, gain=.7)
ecrire('depart', suite([(0, bois(700)), (0, tamb(110, .25, .6)), (.22, bois(700)), (.22, tamb(110, .25, .6)), (.44, bois(1250)), (.44, tamb(150, .4)), (.46, flute(F(79), .35, .5))], 1.0), gain=.7)
ecrire('fleur', suite([(i * .17, kalimba(F(n), 2.4, .8)) for i, n in enumerate((52, 59, 64, 66, 71, 76, 78, 83, 88))] + [(0, voix(F(52), 3.4, .7)), (.5, voix(F(64), 3.0, .5)), (.9, flute(F(76), 1.0, .3)), (1.7, flute(F(83), 1.7, .3)), (0, souffle(1.6, 2200, 2) * .10)], 4.2), gain=.85)
t = T(1.2); ecrire('onde', suite([(0, tamb(48, .9, 1.3)), (0, filtre(R.normal(size=len(t)), 900) * np.sin(np.pi * t / 1.2) ** 2 * 1.2), (.05, ton(300, 90, .7, 5) * .4)], 1.25), gain=.8)
ecrire('pont', suite([(0, ton(130, 340, .3, 6) * .5)] + [(.04 + i * .055, bois(520 + 45 * (i % 3), .8 - i * .05)) for i in range(9)] + [(.56, tamb(120, .3, .6))], .9), gain=.65)
t = T(1.1); f = 95 * (4.2 ** (t / 1.1)) * (1 + .07 * np.sin(2 * np.pi * 9 * t)); ecrire('pousse', suite([(0, np.sin(2 * np.pi * np.cumsum(f) / SR) * np.sin(np.pi * np.minimum(1, t / 1.1)) ** .5), (0, souffle(1.1, 3800, 2) * .22), (1.0, kalimba(F(76), .8, .7))], 1.7), gain=.65)
ecrire('rire', suite([(i * .095, ton(620 + 70 * (i % 2) - 25 * i, 760 - 30 * i, .075, 10)) for i in range(6)], .7), gain=.42)
ecrire('scarabee', suite([(i * .05, bois(1900 + 260 * (i % 3), .7 - .1 * i)) for i in range(4)], .3), gain=.3)
ecrire('voyage', suite([(0, voix(F(45), 2.6, .8)), (.2, voix(F(57), 2.2, .5)), (0, tamb(55, .9, .8))] + [(.15 + i * .08, kalimba(F(n), 1.8, .5)) for i, n in enumerate((69, 76, 81, 72, 79, 84, 88))], 2.8), gain=.8)
def foret(L, Q, b): # mi dorien : marimba qui tourne, gros tronc, flute
    acc = [(40, 52, 59, 64, 67), (45, 57, 61, 64, 69), (43, 55, 59, 62, 67), (38, 54, 57, 62, 66)]
    mel = [[(0, 71, 1.5), (1.5, 73, .5), (2, 74, 1), (3, 71, 1)], [(0, 76, 2), (2, 73, 1), (3, 69, 1)], [(0, 74, 1), (1, 71, .5), (1.5, 74, .5), (2, 78, 1.5), (3.5, 76, .5)], [(0, 74, 1.5), (1.5, 73, .5), (2, 69, 2)],
           [(0, 71, 1.5), (1.5, 74, .5), (2, 78, 1), (3, 76, 1)], [(0, 81, 1.5), (1.5, 78, .5), (2, 76, 2)], [(0, 79, 1), (1, 78, 1), (2, 74, 1), (3, 71, 1)], [(0, 73, 1), (1, 69, 1), (2, 66, 2)]]
    for m in range(24):
        a = acc[m % 4]; o = m * 4
        for q, n in enumerate((1, 3, 4, 2, 3, 1, 4, 3)): poser(L if q % 2 else Q, marimba(F(a[n] + 12), .34 if q in (0, 3, 6) else .22), (o + q * .5) * b)
        for q, v in ((0, 1.0), (1.5, .6), (2.5, .8), (3.5, .45)): poser(L, tamb(66, .55, v * .48), (o + q) * b); poser(L, marimba(F(a[0]), v * .5, 1.2), (o + q) * b)
        for q in range(8): poser(Q, souffle(.06, 6500, 60) * (.20 if q % 2 else .10), (o + q * .5 + (.05 if q % 2 else 0)) * b)   # feuilles secouees
        for q in ((1, 3) if m % 2 else (1, 2.75, 3)): poser(Q, bois(560, .30), (o + q) * b)
        poser(L, voix(F(a[1]), 4 * b, .11), o * b); poser(Q, voix(F(a[2]), 4 * b, .09), o * b)
        if m >= 8:
            for t, n, d in mel[m % 8]:
                poser(Q, flute(F(n), d * b * .94, .25), (o + t) * b)
                if m >= 16: poser(L, flute(F(n - 12 if n > 76 else n - 5 if n in (74, 76) else n - 12), d * b * .94, .11), (o + t) * b); poser(L, kalimba(F(n + 12), 1.2, .11), (o + t) * b)
        if m % 8 == 7: [poser(L, ton(1500 + 300 * i, 2100 + 200 * i, .08, 14) * .09, (o + 2.5 + i * .33) * b) for i in range(4)]   # un oiseau
morceau('m_foret', 112, 24, foret)
def arbremere(L, Q, b): # le coeur bat, la seve monte
    acc = [(40, 55, 59, 64), (36, 55, 60, 64), (45, 57, 60, 67), (43, 54, 59, 62)]
    for m in range(12):
        a = acc[m % 4]; o = m * 4
        for q in (0, 2): poser(L, tamb(50, .8, .9), (o + q) * b); poser(L, tamb(56, .6, .55), (o + q + .38) * b)
        for i, n in enumerate(a): poser(L if i % 2 else Q, voix(F(n), 4.3 * b, .20 if i else .32), o * b)
        for q, n, k in ((.5, 1, 12), (1.25, 3, 12), (2.0, 2, 24), (2.75, 3, 12), (3.5, 2, 12)): poser(Q if k > 12 else L, marimba(F(a[n] + k), .30, 1.4), (o + q) * b); poser(L, kalimba(F(a[n] + k + 12), 2.0, .07), (o + q + .06) * b)
        if m >= 4 and m % 2 == 0: poser(Q, flute(F(a[3] + 12), 1.8 * b, .15), o * b); poser(Q, flute(F(a[2] + 12), 1.8 * b, .13), (o + 2) * b)
        if m >= 4 and m % 2: poser(Q, flute(F(a[1] + 12), 3.4 * b, .14), (o + .5) * b)
morceau('m_arbremere', 69, 12, arbremere)
# terre 4 : la toundra (cloches de glace, grelots, choeur) et le grand sommeil (une berceuse)
def celesta(f, d=1.8, v=1.0): t = T(d); return v * np.minimum(1, t * 600) * (np.sin(2 * np.pi * f * t) * np.exp(-2.6 * t) + .30 * np.sin(2 * np.pi * f * 4.0 * t) * np.exp(-7 * t) + .16 * np.sin(2 * np.pi * f * 6.7 * t) * np.exp(-14 * t))
def cloche(f, d=2.8, v=1.0): t = T(d); return v * np.minimum(1, t * 800) * sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-k * t) for r, a, k in ((.5, .5, 1.1), (1, 1, 1.6), (1.19, .55, 2.2), (1.56, .35, 2.8), (2.0, .55, 3.2), (2.66, .25, 5), (3.76, .18, 8)))
def grelot(v=1.0): t = T(.12); return v * sum(np.sin(2 * np.pi * f * t + p) for f, p in ((5200, 0), (6350, 1), (7480, 2), (8900, .5))) * np.exp(-38 * t) * np.minimum(1, t * 900) * .3
def rafale(d, f0, f1): t = T(d); e = np.sin(np.pi * t / d); x = R.normal(size=len(t)); return filtre(x, f0) * e ** 2 + filtre(x * np.sin(2 * np.pi * (f1 + 120 * np.sin(2 * np.pi * 1.1 * t)) * t), 1600) * e ** 3 * .8
t = T(.55); ecrire('glisse', filtre(R.normal(size=len(t)), 5200) * np.sin(np.pi * t / .55) ** 1.2 * .8 + np.sin(2 * np.pi * np.cumsum(900 + 500 * t) / SR) * np.sin(np.pi * t / .55) ** 2 * .12, gain=.35)
ecrire('choc_glace', suite([(0, celesta(1850, .4, .8)), (.012, celesta(2470, .35, .6)), (0, tamb(170, .25, .8)), (.02, souffle(.2, 6500, 26) * .7)], .5), gain=.65)
ecrire('fonte', suite([(i * .07 + .02 * R.random(), ton(700 + 500 * R.random(), 1500 + 500 * R.random(), .08, 18) * .5) for i in range(6)] + [(0, souffle(.5, 4200, 6) * .4)], .6), gain=.4)
ecrire('traineau', suite([(i * .11, grelot(1.2 - i * .1)) for i in range(7)] + [(0, souffle(.8, 3000, 4) * .5), (0, tamb(110, .3, .7))], .95), gain=.55)
def hou(f, d): t = T(d); e = np.sin(np.pi * t / d) ** .6; p = 2 * np.pi * np.cumsum(f * (1 + .05 * np.sin(np.pi * t / d) + .010 * np.sin(2 * np.pi * 14 * t))) / SR; return e * (np.sin(p) + .18 * np.sin(2 * p) + .06 * filtre(R.normal(size=len(t)), 1500))
ecrire('chouette', suite([(0, hou(430, .22)), (.30, hou(430, .16)), (.50, hou(470, .55)), (.5, souffle(.5, 1400, 5) * .3)], 1.15), gain=.6)
ecrire('vent', rafale(3.4, 700, 480), gain=.75); ecrire('eternue', suite([(0, ton(260, 420, .28, 3) * .6), (.30, souffle(.5, 2600, 7) * 1.4), (.30, ton(520, 130, .4, 6))], .9), gain=.8)
ecrire('craque', suite([(q, bois(1500 + 900 * R.random(), .5 + .5 * R.random())) for q in (0, .05, .13, .17, .28, .31)] + [(0, celesta(2900, .3, .3))], .5), gain=.5)
ecrire('cloche', suite([(0, cloche(F(74), 3.2)), (0, tamb(200, .15, .4))], 3.3), gain=.8); ecrire('congere', suite([(0, souffle(1.1, 1500, 4) * 1.6), (0, tamb(60, .6, 1.2)), (.06, tamb(75, .5)), (.13, souffle(.8, 3500, 6) * .6)], 1.3), gain=.9)
ecrire('cristal', suite([(i * .15, celesta(F(n), 2.6, .8)) for i, n in enumerate((62, 69, 74, 76, 81, 86, 88, 93))] + [(0, voix(F(50), 4.0, .8)), (.4, voix(F(69), 3.6, .45)), (.9, voix(F(74), 3.2, .4)), (1.4, cloche(F(86), 2.4, .25))], 4.6), gain=.85)
t = T(1.9); f = 78 + 62 * np.sin(np.pi * np.minimum(1, t / 1.5)) + 4 * np.sin(2 * np.pi * 17 * t); p = 2 * np.pi * np.cumsum(f) / SR; ecrire('mammouth', filtre(np.tanh(2 * (np.sin(p) + .7 * np.sin(2 * p) + .5 * np.sin(3 * p) + .3 * np.sin(5 * p))) + .2 * R.normal(size=len(t)), 1300) * np.sin(np.pi * t / 1.9) ** .5, gain=.8)
t = T(1.8); ecrire('ronfle', suite([(0, filtre(np.sign(np.sin(2 * np.pi * np.cumsum(34 + 16 * t) / SR)) * .5 + R.normal(size=len(t)) * .5, 520) * np.sin(np.pi * t / 1.8) ** 1.5 * (1 + .5 * np.sign(np.sin(2 * np.pi * 21 * t)))), (1.25, ton(700, 1100, .4, 3) * .10)], 1.9), gain=.7)
def toundra(L, Q, b): # re lydien : cloches de glace, grelots au trot, une flute au loin
    acc = [(38, 57, 62, 66, 69), (40, 56, 62, 64, 71), (35, 54, 59, 62, 69), (43, 55, 59, 66, 71)]
    mel = [[(0, 78, 1.5), (1.5, 76, .5), (2, 74, 1), (3, 69, 1)], [(0, 71, 1), (1, 76, 1.5), (2.5, 74, .5), (3, 71, 1)], [(0, 74, 1.5), (1.5, 73, .5), (2, 71, 1), (3, 66, 1)], [(0, 69, 1), (1, 71, 1), (2, 74, 2)],
           [(0, 78, 1), (1, 81, 1), (2, 80, 1), (3, 78, 1)], [(0, 76, 1.5), (1.5, 78, .5), (2, 80, 2)], [(0, 81, 1.5), (1.5, 78, .5), (2, 74, 1), (3, 71, 1)], [(0, 73, 1), (1, 71, 1), (2, 69, 2)]]
    for m in range(24):
        a = acc[m % 4]; o = m * 4
        for q, n in enumerate((1, 2, 3, 4, 3, 2, 4, 3)): poser(L if q % 2 else Q, celesta(F(a[n] + 12), 1.8, .30 if q in (0, 4) else .19), (o + q * .5) * b)
        for q in range(8): poser(Q if q % 2 else L, grelot(.34 if q % 2 == 0 else .18), (o + q * .5) * b)   # le trot
        for q, v in ((0, .7), (2, .5), (3.5, .28)): poser(L, tamb(72, .5, v), (o + q) * b)
        for q in (1, 3): poser(Q, souffle(.10, 3200, 34) * .30, (o + q) * b)   # un pas dans la neige
        poser(L, voix(F(a[0] + 12), 4.2 * b, .20), o * b); poser(Q, voix(F(a[2]), 4.2 * b, .13), o * b); poser(L, voix(F(a[3]), 4.2 * b, .10), o * b)
        if m % 4 == 0: poser(Q, cloche(F(a[0] + 36), 2.4, .12), o * b)
        if m >= 8:
            for t, n, d in mel[m % 8]:
                poser(Q, flute(F(n), d * b * .95, .23), (o + t) * b)
                if m >= 16: poser(L, celesta(F(n + 12), 1.4, .16), (o + t) * b); poser(L, voix(F(n - 12), max(d * b, .5), .10), (o + t) * b)
morceau('m_toundra', 100, 24, toundra)
def glacier(L, Q, b): # une berceuse un peu tordue : boite a musique, gros ronflement tout en bas
    acc = [(45, 57, 60, 64), (41, 57, 60, 65), (48, 55, 60, 64), (40, 56, 59, 62)]; mel = [[(0, 76, 2), (2, 72, 1)], [(0, 77, 1.5), (1.5, 76, .5), (2, 72, 1)], [(0, 79, 2), (2, 76, 1)], [(0, 74, 1), (1, 71, 1), (2, 68, 1)], [(0, 72, 2), (2, 76, 1)], [(0, 81, 1.5), (1.5, 79, .5), (2, 77, 1)], [(0, 76, 3)], [(0, 71, 1.5), (1.5, 74, .5), (2, 71, 1)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 3
        for q, n in ((0, 1), (1, 2), (2, 3)): poser(L if q % 2 else Q, celesta(F(a[n] + 12), 2.2, .30), (o + q) * b)
        poser(L, voix(F(a[0]), 3.2 * b, .34), o * b); poser(Q, voix(F(a[2]), 3.2 * b, .10), o * b)
        for t, n, d in mel[m % 8]: poser(Q, celesta(F(n + 12), 2.4, .34 if m >= 4 else .18), (o + t) * b); (poser(L, flute(F(n), d * b * .95, .10), (o + t) * b) if m >= 8 else None)
        if m % 2 == 0: poser(L, tamb(46, 1.0, .5), o * b); x = T(1.5 * b); poser(L, filtre(R.normal(size=len(x)), 260) * np.sin(np.pi * x / x[-1]) ** 2 * .8, (o + 1) * b)
        else: poser(Q, filtre(R.normal(size=len(x)), 1500) * np.sin(np.pi * x / x[-1]) ** 2 * .10, (o + 1) * b)
        if m % 4 == 3: poser(Q, ton(1700, 2500, .10, 18) * .12, (o + 2.5) * b); poser(L, ton(1300, 2100, .10, 18) * .09, (o + 2.75) * b)   # deux gouttes
morceau('m_glacier', 80, 12, glacier)
def pouet(f0, f1, d): t = T(d); p = 2 * np.pi * np.cumsum(f0 * (f1 / f0) ** (t / d) * (1 + .02 * np.sin(2 * np.pi * 11 * t))) / SR; return filtre(np.tanh(1.6 * (np.sin(p) + .5 * np.sin(2 * p) + .3 * np.sin(3 * p))), 2200) * np.sin(np.pi * t / d) ** .5
ecrire('mammouton', suite([(0, pouet(330, 430, .16)), (.2, pouet(420, 640, .34))], .6), gain=.5)
print('sons ok')
