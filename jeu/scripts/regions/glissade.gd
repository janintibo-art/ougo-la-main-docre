extends RefCounted
# La Très Grande Glissade : plus d'un kilometre de piste en lacets, des sauts, et des anneaux a viser. On y vient du sommet de la Toundra.
const COTES := [[-74.0, 70.0, -92.0, 0.0, 1], [70.0, -72.0, -58.0, 9.0, 2], [-72.0, 64.0, -24.0, 0.0, 1], [64.0, -70.0, 10.0, -8.0, 2], [-70.0, 72.0, 44.0, 7.0, 1], [72.0, -66.0, 78.0, 0.0, 1]]   # de x, a x, z, ondulation, nombre de vagues
const SAUTS := [[78.0, 1.2, 2.6], [262.0, 1.1, 2.4], [420.0, 1.5, 3.4], [478.0, 1.5, 3.4], [648.0, 1.2, 2.8], [822.0, 1.8, 4.6], [985.0, 1.4, 3.0], [1046.0, 2.0, 5.4]]   # ou, hauteur du tremplin, hauteur de la chute
const VOLS := {78.0: {0.5: -0.3}, 262.0: {0.5: -0.5}, 420.0: {0.42: -0.3, 0.9: -0.8}, 478.0: {0.42: -0.3, 0.9: -0.6, 1.4: -0.5}, 648.0: {0.42: -0.7, 0.9: -1.8}, 822.0: {0.42: -0.6, 0.9: -1.4}, 985.0: {0.42: -0.7, 0.9: -1.7, 1.4: -0.2}, 1046.0: {0.42: -2.1, 0.75: -4.4}}   # les anneaux de chaque saut : quand, et de combien la luge passe plus bas que prevu (mesure par l'essai 184)
const BOSSES := [[168.0, 3], [560.0, 2], [770.0, 2]]   # des dos d'ane : ou, combien
const RAIDES := [[108.0, 28.0, 15.0, true], [300.0, 26.0, 14.0, true], [486.0, 30.0, 17.0, false], [676.0, 28.0, 15.0, true], [858.0, 36.0, 25.0, true], [1003.0, 27.0, 13.0, false]]   # les pentes abruptes : ou, longueur, hauteur, et si la luge y reste collee ; sinon le tremplin d'avant la fait voler par-dessus
const HAUT := 178.0; const PENTE := 0.03; const ELAN := 9.0; const CROISIERE := 17.0; const FREIN := 0.45; const VITE := 27.0; const DEMI := 5.0
static var fil: Array = []   # [longueur, point a plat] tous les metres
static var bout := 0.0; static var trace: PackedVector3Array; static var anneaux: Array = []; static var arrivee := 0.0; static var longueurs: PackedFloat32Array

static func _fil() -> void: # la ligne du milieu, vue du ciel
	var l := PackedVector2Array()
	for i in COTES.size():
		var c: Array = COTES[i]
		for k in 73: var u := k / 72.0; l.append(Vector2(lerpf(c[0], c[1], u), c[2] + c[3] * (1.0 - cos(TAU * c[4] * u)) * 0.5))
		if i < COTES.size() - 1: # le virage, en demi-cercle
			var r: float = (COTES[i + 1][2] - c[2]) / 2.0; var s := signf(c[1] - c[0])
			for k in range(1, 24): var a := PI * k / 24.0; l.append(Vector2(c[1] + s * sin(a) * r, c[2] + r - cos(a) * r))
	fil = []; var s0 := 0.0; var suite := 0.0
	for i in l.size() - 1:
		var d := l[i].distance_to(l[i + 1])
		while suite <= s0 + d: fil.append(l[i].lerp(l[i + 1], (suite - s0) / d)); suite += 1.0
		s0 += d
	bout = fil.size() - 1.0
static func plat(s: float) -> Vector2: var i := clampi(int(s), 0, fil.size() - 2); return fil[i].lerp(fil[i + 1], clampf(s - i, 0.0, 1.0))
static func _pente(s: float) -> float: # la descente, sans les sauts
	var y := HAUT - PENTE * s - 14.0 * smoothstep(3.0, 42.0, s) + 4.2 * smoothstep(bout - 22.0, bout - 4.0, s)   # elle remonte a la fin, pour s'arreter en douceur
	for q in RAIDES: y -= q[2] * smoothstep(q[0], q[0] + q[1], s)
	return y
static func talus(s: float) -> float:
	var y := _pente(s)
	for q in SAUTS: y -= q[2] * smoothstep(q[0] - 6.0, q[0] + 6.0, s)
	return y
static func haut(s: float) -> float: # la hauteur de la piste
	var y := _pente(s)
	for q in SAUTS:
		if s > q[0] + 1.2: y -= q[2]
		elif s > q[0]: y += lerpf(q[1], -q[2], (s - q[0]) / 1.2)
		elif s > q[0] - ELAN: y += q[1] * pow((s - q[0] + ELAN) / ELAN, 2.0)
	for b in BOSSES: if s > b[0] and s < b[0] + b[1] * 13.0: y += 0.55 * (1.0 - cos(TAU * (s - b[0]) / 13.0))
	return y
static func point(s: float) -> Vector3: var p := plat(s); return Vector3(p.x, haut(s), p.y)
static func cote(s: float) -> Vector2: var a := plat(s + 0.5) - plat(s - 0.5); return Vector2(-a.y, a.x).normalized()
static func preparer() -> void:
	if fil: return
	_fil(); arrivee = bout - 26.0; var l: Array[float] = []; var s := 0.0
	while s < bout: l.append(s); s += 2.0
	for q in SAUTS: for k in 11: l.append(q[0] - ELAN + k * 0.9 if k < 10 else q[0]); l.append(q[0] + 1.2)
	l.append(bout); l.sort(); trace = PackedVector3Array(); longueurs = PackedFloat32Array()
	for x in l: if longueurs.is_empty() or x > longueurs[-1] + 0.05: trace.append(point(x)); longueurs.append(x)
	# les anneaux : au sol, d'un bord a l'autre ; en l'air, sur la courbe du saut
	var mis: Array = []; s = 34.0; var n := 0
	while s < arrivee - 6.0:
		var ici := true
		for q in SAUTS: if s > q[0] - 15.0 and s < q[0] + (30.0 if q[0] != 478.0 and q[0] != 985.0 else 52.0): ici = false
		for b in BOSSES: if s > b[0] - 4.0 and s < b[0] + b[1] * 13.0 + 6.0: ici = false
		if ici: var p := point(s); var k: float = [0.0, 2.4, -2.4, 1.6, -1.6][n % 5]; var v := cote(s) * k; mis.append([s, p + Vector3(v.x, 0.9, v.y), false]); n += 1; s += 27.0
		else: s += 1.0
	var allure := PackedFloat32Array(); var v := 3.6   # la vitesse prevue a chaque metre, avec les anneaux
	for i in int(bout):
		var p := haut(i) - haut(i + 1.0); v = sqrt(maxf(v * v + 2.0 * (19.8 * p / (1.0 + p * p) - 0.25 - maxf(0.0, v - CROISIERE) * FREIN), 20.0))
		for a in mis: if int(a[0]) == i: v = maxf(v, minf(v + 1.6, CROISIERE))
		v = minf(v, VITE); allure.append(v)
	for q in SAUTS:
		var va := allure[int(q[0]) - 1]; var vy: float = (2.0 * q[1] / ELAN - PENTE) * va; var y0: float = haut(q[0])
		for k: float in VOLS[q[0]]: var p := plat(q[0] + va * k); mis.append([q[0] + va * k, Vector3(p.x, y0 + vy * k - 6.5 * k * k + 0.9 + VOLS[q[0]][k], p.y), true])
	mis.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); anneaux = mis
static func donnees() -> Dictionary:
	preparer(); var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	var crete: Array = []; var gel: Array = []; var libre: Array = []; var s := 0.0
	while s <= bout:
		var p := plat(s); crete.append(Vector3(p.x, talus(s) + 2.8, p.y)); libre.append([p, 6.6]); s += 3.0
	for i in range(8, int(arrivee), 3): gel.append(plat(i))
	var d := point(0.0); var f := point(bout); var a0 := Vector2(d.x - 8.0, d.z); var a1 := Vector2(f.x - 9.0, f.z); var h0 := d.y; var h1 := f.y
	for c in [a0, a1]: libre.append([c, 13.0])
	var o: Array = [
		{"g": "passage", "id": "sortie_h", "p": a0 + V.call(0, -8.6), "a": 0.0, "vers": "toundra", "mains": 0, "arc": true, "entrer": "Retourner au sommet de la Toundra", "arrive": Vector3(56, 17.6, -61.6), "cap": 0.0},
		{"g": "source", "id": "traineau", "p": a0 + V.call(-5.6, 3.0), "a": 1.2},
		{"g": "panneau", "p": a0 + V.call(1.5, 5.8), "a": -2.2, "txt": ["La Très Grande Glissade ! Peins le traîneau face à la pente et monte dessus. La course part toute seule, et ça descend fort !", "Vise les anneaux : chacun te pousse un peu plus vite. Un anneau raté ? Continue, il en reste plein d'autres.", "Les anneaux bleus se prennent en l'air. Reste au milieu du tremplin !"]},
		{"g": "panneau", "p": a1 + V.call(-6.6, -5.0), "a": 0.9, "txt": ["L'arrivée ! Un tiers des anneaux : la médaille de bois. Les deux tiers : la médaille d'os. Presque tous : la médaille d'ambre.", "Chaque médaille fait apparaître un œuf, juste ici."]},
		{"g": "passage", "id": "remonte_h", "p": a1 + V.call(0, -9.4), "a": 0.0, "vers": "glissade", "mains": 0, "arc": true, "entrer": "Remonter tout en haut", "arrive": Vector3(a0.x, h0, a0.y), "cap": PI / 2},
		{"g": "passage", "id": "sortie_h2", "p": a1 + V.call(0, 9.4), "a": PI, "vers": "toundra", "mains": 0, "arc": true, "entrer": "Retourner au sommet de la Toundra", "arrive": Vector3(56, 17.6, -61.6), "cap": 0.0},
		{"g": "oeuf", "id": "oeuf_h1", "don": "ambres", "p": a1 + V.call(-7.4, -1.6), "a": 1.5, "cond": ["glisse_bois"]}, {"g": "oeuf", "id": "oeuf_h2", "don": "ambres", "p": a1 + V.call(-7.8, 1.2), "a": 1.5, "cond": ["glisse_os"]}, {"g": "oeuf", "id": "oeuf_h3", "don": "vie", "p": a1 + V.call(-7.2, 4.0), "a": 1.5, "cond": ["glisse_ambre"]},
		{"g": "glisse", "id": "glisse", "p": plat(6.0)},
		{"g": "ambre", "p": a0 + V.call(-6.0, -3.4)}, {"g": "ambre", "p": a1 + V.call(5.4, 6.6)},
	]
	var k := 0
	for x: float in [24.0, 140.0, 236.0, 330.0, 405.0, 520.0, 625.0, 735.0, 805.0, 900.0, 965.0, 1028.0]: # les mammoutons et les fanions regardent passer la course, depuis les talus
		if x > arrivee - 4.0: break
		var c := cote(x) * (8.2 if k % 2 else -8.2); var q := plat(x) + c; var a := atan2(-c.x, -c.y); libre.append([q, 2.0]); var p := {"g": "decor", "m": ["mammouton", "fanion", "igloo"][k % 3], "p": q, "r": 0.0, "a": a}; if k % 3 == 2: p.p = plat(x) + c * 1.3
		o.append(p); k += 1
	return {
	"nom": "La Très Grande Glissade", "taille": 240.0, "pas": 0.6, "base": 20.0, "houle": 2.0, "eau": -20.0, "depart": Vector3(a0.x, h0, a0.y), "musique": "toundra", "bord": 113.0, "mur": 420.0, "palette": "toundra", "raide": 0.24, "vite": VITE, "croisiere": CROISIERE, "frein": FREIN,
	"buts": [["glisse_bois", "perle", "#c98a4a"], ["glisse_os", "perle", "#f4ead2"], ["glisse_ambre", "perle", "#ffb020"]],
	"formes": [["piste", crete, 90.0], ["fosse", a0, 15.0, h0 + 5.5], ["fosse", a1, 16.0, h1 + 5.5], ["fosse", a0, 9.0, h0], ["fosse", a1, 10.0, h1], ["piste", Array(trace), DEMI], ["gel", gel, 3.7]],
	"decor": {"sapin": 190, "pic": 60, "perceneige": 220, "rocneige": 40, "lueurs": 60},
	"libre": libre, "objets": o}

static func objectif(m: Monde) -> String:
	var p: Vector3 = m.heros.global_position; var c := point(bout)
	if Vector2(p.x - c.x, p.z - c.z).length() < 20.0: return "Ouvre les œufs des médailles, ou remonte pour faire mieux" if not Etat.fait("glisse_ambre") else "La médaille d'ambre est à toi !"
	return "Vise les anneaux jusqu'à l'arrivée" if m.heros.monture else "Peins le traîneau face à la pente et monte dessus"
