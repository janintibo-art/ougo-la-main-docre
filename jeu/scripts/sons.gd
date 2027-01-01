extends Node
var lots := {}; var joueurs: Array[AudioStreamPlayer3D] = []; var i := 0; var mus: AudioStreamPlayer; var morceau := ""
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for n in ["Bruitages", "Musique"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n)
	for k in 14: var p := AudioStreamPlayer3D.new(); p.bus = "Bruitages"; p.unit_size = 14.0; p.max_distance = 60.0; p.attenuation_filter_cutoff_hz = 20500; add_child(p); joueurs.append(p)
	mus = AudioStreamPlayer.new(); mus.bus = "Musique"; add_child(mus); nature = AudioStreamPlayer.new(); nature.bus = "Bruitages"; add_child(nature); regler()
func regler() -> void:
	AudioServer.set_bus_volume_db(1, linear_to_db(maxf(Etat.reglages.son, 0.001))); AudioServer.set_bus_volume_db(2, linear_to_db(maxf(Etat.reglages.musique, 0.001) * 0.8))
func flux(n: String) -> AudioStream:
	if not lots.has(n): lots[n] = null; for e: String in ["wav", "ogg"]: if ResourceLoader.exists("res://sons/%s.%s" % [n, e]): lots[n] = load("res://sons/%s.%s" % [n, e])
	return lots[n]
func jouer(n: String, p := Vector3.ZERO, vol := 1.0, ton := 0.0) -> void:
	var f := flux(n)
	if f == null or not is_inside_tree(): return
	var j := joueurs[i % joueurs.size()]; i += 1; j.stream = f; j.global_position = p; j.volume_db = linear_to_db(vol); j.pitch_scale = ton if ton > 0.0 else randf_range(0.95, 1.06); j.play()
# La musique d'un lieu se promene : le theme, un silence ou l'on entend la nature, une balade, un silence, une reverie, une danse... jamais deux fois de suite le meme. Celles des gardiens tournent en boucle.
const AMBIANCE := {"page": "coeur", "nid": "falaises"}   # les autres grottes : des gouttes
var nature: AudioStreamPlayer; var suite: Array[String] = []; var sac: Array[String] = []; var joue := ""; var reste := 0.0; var calme := false; var fondu: Tween; var souffle: Tween
func lieu(n: String) -> String: return n.trim_suffix("_fin")
func _glisser(quoi: AudioStreamPlayer, avant: Tween, vol: float, d: float) -> Tween:
	if avant: avant.kill()
	var t := create_tween(); t.tween_property(quoi, "volume_db", vol, d); return t
func musique(n: String) -> void:
	if n == morceau: return
	morceau = n; suite = []; var b := lieu(n)
	for f: String in ["m_" + b + "_b", "m_" + b + "_c", "m_" + b + "_d"]: if flux(f): suite.append(f)
	if suite: suite.append("m_" + n)
	var a: String = "a_" + b if ResourceLoader.exists("res://sons/a_%s.ogg" % b) else "a_" + str(AMBIANCE.get(b, "grotte"))
	var s: AudioStream = flux(a) if suite else null
	if s is AudioStreamOggVorbis: s.loop = true
	if nature.stream != s: nature.stream = s; nature.volume_db = -30.0; if s: nature.play(randf() * s.get_length())
	sac = []; _lancer("m_" + n)
func _lancer(n: String) -> void:
	joue = n; calme = false; sac.erase(n); var f := flux(n); reste = f.get_length() if f else 0.0
	if f is AudioStreamWAV: f.loop_mode = AudioStreamWAV.LOOP_FORWARD; f.loop_begin = 0; f.loop_end = int(f.get_length() * f.mix_rate)   # le theme boucle : sa fin s'eteint sur son debut
	elif f is AudioStreamOggVorbis: f.loop = suite.is_empty()   # un gardien : son theme tourne
	mus.stream = f; mus.play(); mus.volume_db = -30.0; fondu = _glisser(mus, fondu, 0.0, 1.2)
	if suite: souffle = _glisser(nature, souffle, -7.0, 3.0)
func _process(dt: float) -> void:
	if suite.is_empty(): return
	reste -= dt
	if reste > 0.0: return
	if not calme: calme = true; reste = randf_range(14.0, 30.0); fondu = _glisser(mus, fondu, -60.0, 5.0); souffle = _glisser(nature, souffle, 0.0, 5.0); return
	if sac.is_empty(): sac = suite.duplicate(); sac.erase(joue)
	_lancer(sac.pick_random())
