# Instruments communs aux fabriques de sons (sons.py, sons_volcan.py) : tout est calcule, aucun enregistrement
# les fonctions tirent leur hasard de R, seme a 1 : ne pas changer leurs tirages, les sons deja livres en dependent
import numpy as np, wave, sys
D = sys.argv[-1]; SR = 32000; R = np.random.default_rng(1)
def ecrire(n, s, ste=False, gain=.8):
    s = np.asarray(s); m = np.abs(s).max(); s = s / m * gain if m > 0 else s
    w = wave.open(f'{D}/{n}.wav', 'wb'); w.setnchannels(2 if ste else 1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(s, -1, 1) * 32767).astype('<i2').tobytes()); w.close()
T = lambda d: np.arange(int(d * SR)) / SR
def ton(f0, f1, d, k=6, forme=1.0): t = T(d); f = f0 * (f1 / f0) ** (t / d); return np.sin(2 * np.pi * np.cumsum(f) / SR) ** 1 * np.exp(-k * t) * np.minimum(1, t * 300)
def filtre(x, fc): f = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / SR); return np.fft.irfft(f / (1 + (q / fc) ** 4), len(x))
def souffle(d, fc, k=8): t = T(d); return filtre(R.normal(size=len(t)), fc) * np.exp(-k * t) * np.minimum(1, t * 200)
def kalimba(f, d=1.6, v=1.0): t = T(d); return v * np.minimum(1, t * 400) * (np.sin(2 * np.pi * f * t) * np.exp(-3.2 * t) + .35 * np.sin(2 * np.pi * f * 2.0 * t) * np.exp(-6 * t) + .22 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-16 * t))
def flute(f, d, v=1.0): t = T(d); vib = 1 + .006 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t * 3); p = 2 * np.pi * np.cumsum(f * vib) / SR; e = np.minimum(1, t * 14) * np.minimum(1, (d - t) * 9); return v * e * (np.sin(p) + .25 * np.sin(2 * p) + .1 * np.sin(3 * p) + .05 * filtre(R.normal(size=len(t)), 3500))
def tamb(f=95, d=.5, v=1.0): t = T(d); return v * (np.sin(2 * np.pi * np.cumsum(f * (1 + 1.3 * np.exp(-28 * t))) / SR) * np.exp(-9 * t) + .25 * souffle(d, 1800, 40)[:len(t)])
def bois(f=820, v=1.0): t = T(.13); return v * (np.sin(2 * np.pi * f * t) + .5 * np.sin(2 * np.pi * f * 2.7 * t)) * np.exp(-42 * t)
def poser(b, s, t): i = int(t * SR); n = min(len(s), len(b) - i); b[i:i + n] += s[:n]; r = s[n:]; b[:len(r)] += r[:len(b)] if len(r) else 0   # la queue revient au debut : boucle sans couture
def suite(l, d): b = np.zeros(int(d * SR)); [poser(b, s, t) for t, s in l]; return b
F = lambda n: 440 * 2 ** ((n - 69) / 12)
def morceau(nom, bpm, mesures, f):
    b = 60 / bpm; L = np.zeros(int(mesures * 4 * b * SR)); Q = L.copy(); f(L, Q, b); e = np.zeros_like(L)
    for d, g in ((.31, .28), (.47, .18)): e += np.roll(L + Q, int(d * SR)) * g
    ecrire(nom, np.stack([L + Q * .55 + e * .8, L * .8 + Q + np.roll(e, 400)], 1), True, .6)
def coa(f=150, d=.26, v=1.0): t = T(d); g = np.sin(2 * np.pi * np.cumsum(f * (1 + .5 * t / d)) / SR); return v * np.tanh(2 * g) * (.5 + .5 * np.sign(np.sin(2 * np.pi * 38 * t))) * np.sin(np.pi * t / d) ** .7
def marimba(f, v=1.0, d=.9): t = T(d); return v * np.minimum(1, t * 700) * (np.sin(2 * np.pi * f * t) * np.exp(-6.5 * t) + .34 * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-19 * t) + .10 * np.sin(2 * np.pi * f * 9.1 * t) * np.exp(-45 * t))
def voix(f, d, v=1.0): # un choeur tres doux
    t = T(d); e = np.minimum(1, t / (d * .3)) * np.minimum(1, (d - t) / (d * .3)); s = 0
    for k, dec in enumerate((-.004, .0, .005)):
        p = 2 * np.pi * np.cumsum(f * (1 + dec + .004 * np.sin(2 * np.pi * (4.1 + k * .5) * t + k * 2))) / SR; s = s + np.sin(p) + .42 * np.sin(2 * p) + .20 * np.sin(3 * p) + .07 * np.sin(4 * p)
    return v * e * s / 3
def celesta(f, d=1.8, v=1.0): t = T(d); return v * np.minimum(1, t * 600) * (np.sin(2 * np.pi * f * t) * np.exp(-2.6 * t) + .30 * np.sin(2 * np.pi * f * 4.0 * t) * np.exp(-7 * t) + .16 * np.sin(2 * np.pi * f * 6.7 * t) * np.exp(-14 * t))
def cloche(f, d=2.8, v=1.0): t = T(d); return v * np.minimum(1, t * 800) * sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-k * t) for r, a, k in ((.5, .5, 1.1), (1, 1, 1.6), (1.19, .55, 2.2), (1.56, .35, 2.8), (2.0, .55, 3.2), (2.66, .25, 5), (3.76, .18, 8)))
def grelot(v=1.0): t = T(.12); return v * sum(np.sin(2 * np.pi * f * t + p) for f, p in ((5200, 0), (6350, 1), (7480, 2), (8900, .5))) * np.exp(-38 * t) * np.minimum(1, t * 900) * .3
def rafale(d, f0, f1): t = T(d); e = np.sin(np.pi * t / d); x = R.normal(size=len(t)); return filtre(x, f0) * e ** 2 + filtre(x * np.sin(2 * np.pi * (f1 + 120 * np.sin(2 * np.pi * 1.1 * t)) * t), 1600) * e ** 3 * .8
def hou(f, d): t = T(d); e = np.sin(np.pi * t / d) ** .6; p = 2 * np.pi * np.cumsum(f * (1 + .05 * np.sin(np.pi * t / d) + .010 * np.sin(2 * np.pi * 14 * t))) / SR; return e * (np.sin(p) + .18 * np.sin(2 * p) + .06 * filtre(R.normal(size=len(t)), 1500))
def pouet(f0, f1, d): t = T(d); p = 2 * np.pi * np.cumsum(f0 * (f1 / f0) ** (t / d) * (1 + .02 * np.sin(2 * np.pi * 11 * t))) / SR; return filtre(np.tanh(1.6 * (np.sin(p) + .5 * np.sin(2 * p) + .3 * np.sin(3 * p))), 2200) * np.sin(np.pi * t / d) ** .5
# terre 5 : gorges, vapeur, cordes pincees et calebasses. Une courbe est une liste de points (temps, valeur)
def courbe(d, *p, l=.03): x, y = zip(*p); n = int(l * SR) | 1; h = np.hanning(n); return np.convolve(np.pad(np.interp(T(d), x, y), n // 2, 'edge'), h / h.sum(), 'valid')
def lent(n, fc): x = filtre(R.normal(size=n), fc); return x / x.std()   # un hasard qui prend son temps
def bande(x, c, l=.5): q = np.maximum(np.fft.rfftfreq(len(x), 1 / SR), 1); y = np.fft.irfft(np.fft.rfft(x) * np.exp(-.5 * (np.log2(q / c) / l) ** 2), len(x)); return y / y.std()   # du bruit autour de c, large de l octaves
def vapeur(c, l): return lent(len(c), l) * np.sin(2 * np.pi * np.cumsum(c) / SR)   # un souffle dont la hauteur suit c ; plus l est petit, plus il siffle
def crepite(d, n, f0=2500, f1=7000): b = np.zeros(int(d * SR)); [poser(b, ton(f, f * .8, .02, 260) * R.random() ** 2, t) for t, f in zip(R.random(n) * (d - .03), f0 + (f1 - f0) * R.random(n))]; return b
def bulle(f, d=.2, v=1.0, m=2.1): t = T(d) / d; p = 2 * np.pi * np.cumsum(f * m ** (t ** 1.4)) / SR; return v * (np.sin(p) + .25 * np.sin(2 * p)) * np.minimum(1, t * 9) * (1 - t) ** 1.5 * 1.5   # blop : le son monte pendant que la bulle creve
def gosier(d, f, a, b, e, g=((0, 0),), pente=1.2, air=.06): # une voix : hauteur f, bouche a et b (formants), force e, raclement g
    f = courbe(d, *f, l=min(.09, d * .12)); a, b, e, g = (courbe(d, *x) for x in (a, b, e, g)); n = len(f); f = f * (1 + .007 * lent(n, 11)); p = 2 * np.pi * np.cumsum(f) / SR; s = w = 0
    for k in range(1, int(7500 / f.min())):
        q = k * f; m = k ** -pente * (1 / (1 + ((q - a) / (60 + .16 * a)) ** 2) + .85 / (1 + ((q - b) / (80 + .14 * b)) ** 2) + .2 / (1 + ((q - 1.6 * b - 500) / 400) ** 2) + .03) * np.clip((7500 - q) / 3000, 0, 1); s = s + m * np.sin(k * p); w = w + m * m
    return e * (s / np.sqrt(w) + air * vapeur(b, 700)) * (1 - g * (.5 + .5 * np.sin(2 * np.pi * 27 * T(d) + .8 * lent(n, 7))) ** 1.5)
def ronronne(d, e, r, boucle=False): # ronron : des petits coups de gorge (r par seconde) dans une grosse poitrine, et le souffle qui va avec
    e, r = courbe(d, *e), courbe(d, *r); n = len(e); r = r * (round(r.sum() / SR) * SR / r.sum() if boucle else 1); ph = np.cumsum(r) / SR; x = np.zeros((3, n)); t = T(.12)
    for i in range(int(ph[-1] + .5)): j = int(np.searchsorted(ph, max(0, i + .035 * R.normal()))) % n; v = e[j] * (1 + .14 * R.normal()); x[i % 3, j] += v; x[i % 3, (j + int(.36 * SR / r[j])) % n] -= .5 * v
    h = [sum(a * np.sin(2 * np.pi * f * u * t) * np.exp(-k * np.maximum(0, t - r)) * np.clip((t - r) * 400, 0, 1) for f, a, k, r in ((92, .8, 68, .011), (176, 1, 82, .006), (285, 1, 98, .009), (450, .85, 125, .003), (740, .6, 170, .005), (1220, .32, 230, 0))) + filtre(R.normal(size=len(t)), 1700) * np.exp(-150 * t) * .3 for u in (.92, 1, 1.09)]   # jamais deux coups pareils de suite
    return sum(np.fft.irfft(np.fft.rfft(a) * np.fft.rfft(c, n), n) for a, c in zip(x, h)) + bande(R.normal(size=n), 620, .7) * e * (.6 + .4 * np.cos(2 * np.pi * ph)) * .09
def basse(f, d, v=1.0): t = T(d); p = 2 * np.pi * f * t; return v * np.minimum(1, t * 130) * np.minimum(1, (d - t) * 25) * np.exp(-1.6 * t) * (np.sin(p) + .62 * np.sin(2 * p) + .30 * np.sin(3 * p) + .12 * np.sin(4 * p) + .05 * np.sin(6 * p)) * (1 - .45 * np.minimum(1, t * 6) * (.5 - .5 * np.cos(2 * np.pi * 25 * t)))   # ronde, et elle ronronne
def pizz(f, v=1.0, d=.6): t = T(d); return v * np.minimum(1, t * 900) * np.minimum(1, (d - t) * 40) * (sum(np.sin(np.pi * k * .23) / k ** 1.15 * np.sin(2 * np.pi * f * k * (1 + .0002 * k * k) * t) * np.exp(-(5 + 1.9 * k) * (f / 220) ** .35 * t) for k in range(1, min(13, int(9000 / f)))) + .10 * souffle(d, 1500, 90))
def flutiau(f, d, v=1.0): t = T(d); p = 2 * np.pi * np.cumsum(f * (1 - .055 * np.exp(-42 * t)) * (1 + .007 * np.sin(2 * np.pi * 5.6 * t) * np.clip(t * 3 - .6, 0, 1))) / SR; return v * np.minimum(1, t * 55) * np.minimum(1, (d - t) * 22) * (1 - .25 * np.minimum(1, t * 4)) * (np.sin(p) + .30 * np.sin(2 * p) + .13 * np.sin(3 * p) + .04 * np.sin(4 * p) + .10 * np.exp(-30 * t) * lent(len(t), 3800))   # flute espiegle : chaque note arrive par en dessous
def calebasse(v=1.0, d=.10): t = T(d); return v * .3 * bande(R.normal(size=len(t)), 5200, .45) * np.minimum(1, t / (d * .3)) ** 1.5 * np.exp(-np.maximum(0, t - d * .3) * 3.2 / d) * np.minimum(1, (d - t) * 200)   # des graines qui glissent puis tombent
def udu(f, v=1.0, d=.34): t = T(d); return v * np.minimum(1, t * 250) * np.exp(-11 * t) * np.minimum(1, (d - t) * 40) * (np.sin(2 * np.pi * np.cumsum(f * (1.75 - .75 * np.exp(-17 * t))) / SR) + .12 * souffle(d, 1200, 60))   # jarre frappee du plat de la main : « boup »
def patte(v=1.0): t = T(.12); return v * (.8 * souffle(.12, 1300, 42) + .5 * np.sin(2 * np.pi * 210 * t) * np.exp(-40 * t)) * np.minimum(1, (.12 - t) * 60)   # deux coussinets qui tapent
def tasser(L, Q, s=.6): # rabote sans saturer les plus gros coups d'un morceau (au-dela de s fois la crete) : le reste peut monter
    i = np.arange(0, len(L), 128); m = np.maximum.reduceat(np.abs(L) + np.abs(Q), i); m = np.max([np.roll(m, k) for k in range(-3, 4)], 0); h = np.hanning(9)[1:-1]; m = sum(np.roll(m, k - 3) * v for k, v in enumerate(h / h.sum()))
    g = np.interp(np.arange(len(L)), i + 64, np.minimum(1, s * m.max() / np.maximum(m, 1e-9)) ** .75, period=len(L)); L *= g; Q *= g
