extends Node
var lots := {}; var joueurs: Array[AudioStreamPlayer3D] = []; var i := 0; var mus: AudioStreamPlayer; var morceau := ""
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for n in ["Bruitages", "Musique"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n)
	for k in 14: var p := AudioStreamPlayer3D.new(); p.bus = "Bruitages"; p.unit_size = 14.0; p.max_distance = 60.0; p.attenuation_filter_cutoff_hz = 20500; add_child(p); joueurs.append(p)
	mus = AudioStreamPlayer.new(); mus.bus = "Musique"; add_child(mus); regler()
func regler() -> void:
	AudioServer.set_bus_volume_db(1, linear_to_db(maxf(Etat.reglages.son, 0.001))); AudioServer.set_bus_volume_db(2, linear_to_db(maxf(Etat.reglages.musique, 0.001) * 0.8))
func flux(n: String) -> AudioStream:
	if not lots.has(n): lots[n] = load("res://sons/%s.wav" % n) if ResourceLoader.exists("res://sons/%s.wav" % n) else null
	return lots[n]
func jouer(n: String, p := Vector3.ZERO, vol := 1.0, ton := 0.0) -> void:
	var f := flux(n)
	if f == null or not is_inside_tree(): return
	var j := joueurs[i % joueurs.size()]; i += 1; j.stream = f; j.global_position = p; j.volume_db = linear_to_db(vol); j.pitch_scale = ton if ton > 0.0 else randf_range(0.95, 1.06); j.play()
func musique(n: String) -> void:
	if n == morceau: return
	morceau = n; var f := flux("m_" + n)
	if f is AudioStreamWAV: f.loop_mode = AudioStreamWAV.LOOP_FORWARD; f.loop_begin = 0; f.loop_end = int(f.get_length() * f.mix_rate)
	mus.stream = f; mus.play(); mus.volume_db = -30; create_tween().tween_property(mus, "volume_db", 0.0, 1.2)
