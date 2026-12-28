extends Node
# Captures : godot res://tools/photo.tscn -- nom1 nom2 ...  (resultat dans captures/)
var j: Jeu
const VUES := {
	"titre": {}, "commandes": {},
	"depart": {"p": Vector3(0, 0, 63.5), "l": 0.35, "t": -0.6, "r": 9.0},
	"copie": {"p": Vector3(-0.5, 0, 59.2), "l": 0.5, "t": -0.5, "r": 8.0, "c": ["bloc"], "f": [["bloc", Vector3(-0.6, 0, 57.3)]]},
	"village": {"p": Vector3(1.5, 0, 21), "l": 0.3, "t": -0.45, "r": 13.0, "c": ["bloc", "feu", "tambour"], "vers": 3.0},
	"riviere": {"p": Vector3(-2, 0, -4.4), "l": 0.5, "t": -0.55, "r": 11.0, "c": ["bloc", "rondin"], "f": [["rondin", Vector3(-2, -0.87, -7)], ["rondin", Vector3(-2.3, -0.87, -10.8)]]},
	"dalles": {"p": Vector3(37, 0, 34), "l": 0.3, "t": -0.6, "r": 14.0, "c": ["bloc", "rondin"], "f": [["bloc", Vector3(37, 0.1, 26)]], "vers": 0.0},
	"plateau": {"p": Vector3(-38, 8.3, -36), "l": 0.9, "t": -0.35, "r": 14.0, "c": ["bloc", "ptero"], "vers": 2.2},
	"plane": {"p": Vector3(-29, 9.5, -42.5), "l": 2.4, "t": -0.3, "r": 10.0, "c": ["bloc", "ptero"], "vers": 2.0, "ptero": true},
	"camp": {"p": Vector3(30, 1, -24), "l": 0.3, "t": -0.45, "r": 11.0, "c": ["bloc", "raptounet"], "f": [["raptounet", Vector3(32, 1.2, -26)]]},
	"feux": {"p": Vector3(26, 0, -47), "l": 0.25, "t": -0.55, "r": 13.0, "c": ["bloc", "feu"], "f": [["feu", Vector3(23.5, 0.1, -47.2)], ["feu", Vector3(28.4, 0.1, -47.4)]], "att": 40},
	"blanc": {"p": Vector3(8, 0, -40), "l": 0.15, "t": -0.35, "r": 13.0, "c": ["bloc"], "faits": ["main_rouge", "main_jaune"], "vers": 3.14},
	"grotte_porte": {"p": Vector3(10, 0, -64), "l": 0.2, "t": -0.35, "r": 11.0, "c": ["bloc"], "faits": ["main_rouge", "main_jaune", "main_bleue"], "vers": 3.14},
	"libellule": {"p": Vector3(44, 0, -46), "l": 0.9, "t": -0.4, "r": 12.0, "c": ["bloc"]},
	"g_entree": {"reg": "grotte", "p": Vector3(0, 0, 47), "l": 0.3, "t": -0.55, "r": 11.0, "c": ["bloc", "champilampe"]},
	"g_noir": {"reg": "grotte", "p": Vector3(1, 0, 22), "l": 0.2, "t": -0.65, "r": 13.0, "c": ["bloc", "champilampe"], "f": [["champilampe", Vector3(-4.3, 0.1, 22.5)], ["champilampe", Vector3(4, 0.1, 21)]], "att": 90},
	"g_boss": {"reg": "grotte", "p": Vector3(1, 0, -34), "l": 0.2, "t": -0.5, "r": 13.0, "c": ["bloc", "champilampe"], "f": [["bloc", Vector3(0, 0.1, -37)]], "att": 60, "vers": 3.14},
	"carte": {"p": Vector3(1.5, 0, 21), "c": ["bloc"], "faits": ["main_rouge"], "ecran": "carte"},
	"roue": {"p": Vector3(1.5, 0, 21), "c": ["bloc", "rondin", "tambour", "feu", "champilampe", "raptounet", "mammouton", "ptero"], "ecran": "roue"},
	"apprend": {"p": Vector3(-3.0, 0, 16.6), "l": 0.4, "t": -0.45, "r": 8.0, "c": ["bloc", "tambour"], "apprend": "tambour", "vers": -2.4},
	"visage": {"p": Vector3(1.0, 0, 20.5), "l": 0.25, "t": -0.12, "r": 3.4, "c": ["bloc"], "vers": 0.35},
	"pip": {"p": Vector3(3.6, 0, 14.0), "l": 0.2, "t": -0.2, "r": 4.5, "c": ["bloc"], "vers": 2.6},
	"mammouton": {"p": Vector3(40.3, 1, -30.0), "l": 0.9, "t": -0.25, "r": 5.5, "c": ["raptounet"], "faits": ["camp"], "f": [["raptounet", Vector3(41.5, 1.2, -29)]], "vers": 2.4, "att": 40},
	"auroch": {"reg": "grotte", "p": Vector3(0, 0, -38.5), "l": 0.5, "t": -0.25, "r": 7.5, "c": ["bloc"], "att": 30, "vers": 3.14},
	"griffouille": {"p": Vector3(35, 1, -26.0), "l": 0.3, "t": -0.25, "r": 5.0, "c": ["raptounet"], "f": [["raptounet", Vector3(36, 1.2, -27)]], "vers": 2.8, "att": 40},
	"dessus": {"p": Vector3(0, 0, 8), "haut": 120.0},
	"porte_marais": {"p": Vector3(-62, 0, -20), "l": 1.3, "t": -0.35, "r": 11.0, "c": ["bloc"], "faits": ["auroch"], "vers": -1.6, "att": 60},
	"m_dessus": {"reg": "marais", "p": Vector3(22, 0, 12), "haut": 120.0},
	"m_dessus_bas": {"reg": "marais", "p": Vector3(22, 0, 12), "haut": 120.0, "basse": true},
	"m_entree": {"reg": "marais", "p": Vector3(52, 0, 7), "l": 1.25, "t": -0.32, "r": 10.0, "c": ["bloc", "filant"], "vers": -1.7, "f": [["filant", Vector3(43.5, -0.57, 7)]]},
	"m_village": {"reg": "marais", "p": Vector3(22, 0, 12.5), "l": 0.35, "t": -0.35, "r": 14.0, "c": ["bloc", "filant", "luciole"], "faits": ["lampe_n"], "vers": 0.4},
	"m_mangrove": {"reg": "marais", "p": Vector3(15.4, 0.4, -39.0), "l": 0.25, "t": -0.42, "r": 12.0, "c": ["bloc", "luciole"], "peint": "luciole", "att": 150, "vers": -2.5},
	"m_lampe": {"reg": "marais", "p": Vector3(4.5, 2.4, -58), "l": 0.35, "t": -0.12, "r": 12.0, "c": ["bloc", "luciole"], "faits": ["lampe_n"], "att": 60, "vers": 0.4},
	"m_grenouille": {"reg": "marais", "p": Vector3(-6.5, 0, 37.5), "l": 1.15, "t": -0.4, "r": 11.0, "c": ["bloc", "grenouille"], "vers": -1.3},
	"m_bassin": {"reg": "marais", "p": Vector3(-39.5, 0, 0), "l": 0.75, "t": -0.45, "r": 14.0, "c": ["bloc", "filant"], "vers": -2.4},
	"m_bassin_bas": {"reg": "marais", "p": Vector3(-42.5, -1.2, -11), "l": 0.75, "t": -0.5, "r": 13.0, "c": ["bloc", "filant"], "basse": true, "f": [["bloc", Vector3(-40.5, -1.2, -15)]], "vers": -2.4, "att": 60},
	"m_gueule": {"reg": "marais", "p": Vector3(-7.5, -1.2, 11), "l": 0.2, "t": -0.18, "r": 9.0, "c": ["bloc", "filant"], "basse": true, "faits": ["lampe_n", "lampe_s", "lampe_o"], "vers": 3.1, "att": 60},
	"m_chorale": {"reg": "marais", "p": Vector3(-44, 0, -52.4), "l": 0.25, "t": -0.35, "r": 9.0, "c": ["bloc", "filant"], "vers": 3.0},
	"m_tour": {"reg": "marais", "p": Vector3(63, 0, -40.5), "l": 0.2, "t": -0.12, "r": 12.0, "c": ["bloc", "luciole"], "peint": "luciole", "vers": 3.0, "att": 90},
	"m_yeux": {"reg": "marais", "p": Vector3(22, 0, 48), "l": 0.3, "t": -0.45, "r": 13.0, "c": ["bloc", "champilampe"], "f": [["champilampe", Vector3(17, 0.1, 48)]], "vers": 0.4, "att": 60},
	"v_dessus": {"reg": "ventre", "p": Vector3(0, 0, 45), "haut": 95.0},
	"v_bassin": {"reg": "ventre", "p": Vector3(1.5, 0, 28.5), "l": 0.2, "t": -0.5, "r": 11.0, "c": ["bloc", "filant"]},
	"v_ecluse": {"reg": "ventre", "p": Vector3(-7.4, 0, -4), "l": 0.5, "t": -0.5, "r": 13.0, "c": ["bloc", "filant"], "vers": 2.6},
	"v_noir": {"reg": "ventre", "p": Vector3(14.5, 0.55, -36), "l": 0.5, "t": -0.5, "r": 12.0, "c": ["bloc", "grenouille", "luciole"], "peint": "luciole", "vers": 2.0, "att": 90},
	"v_boss": {"reg": "ventre", "p": Vector3(37, 0, 14.5), "l": 0.25, "t": -0.42, "r": 14.0, "c": ["bloc", "champilampe"], "vers": 3.0, "att": 110},
	"m_carte": {"reg": "marais", "p": Vector3(22, 0, 12), "c": ["bloc"], "faits": ["vu_marais", "lampe_n"], "ecran": "carte"},
	"m_roue": {"reg": "marais", "p": Vector3(22, 0, 12), "c": ["bloc", "rondin", "tambour", "feu", "champilampe", "raptounet", "mammouton", "ptero", "filant", "grenouille", "luciole"], "ecran": "roue"},
}
func _ready() -> void:
	Engine.max_fps = 0; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Etat.fichier = "user://essai.json"; AudioServer.set_bus_mute(0, true)
	j = load("res://jeu.tscn").instantiate(); add_child(j)
	for n in OS.get_cmdline_user_args():
		if not VUES.has(n): continue
		var v: Dictionary = VUES[n]
		if n == "titre" or n == "commandes":
			if n == "commandes": j.commandes()
			await images(40); await photo(n); continue
		Etat.neuf()
		for f in v.get("faits", []): Etat.faire(f)
		for c in v.get("c", []): Etat.apprendre(c)
		j.charger(v.get("reg", "vallee"), v.p); j.hud.ecran = ""; j.joue = true; j.heros.bloque = false; j.hud.avis_t = 0; j.heros.corps.rotation.y = v.get("vers", PI); j.lacet = v.get("l", 0.3); j.tangage = v.get("t", -0.5); j.recul = v.get("r", 9.0); j.recul_vu = j.recul
		for f in v.get("f", []): var o := j.monde.creer_copie(f[0], f[1], PI if f[0] != "rondin" else 0.05); j.heros.copies.append(o)
		if v.get("basse"): j.monde.maree_vite(true)
		if v.has("peint"): Etat.choisi = Etat.connus.find(v.peint); j.heros.peindre()
		if v.get("ptero"): j.heros.peindre(); j.heros.set_physics_process(true)
		if v.has("apprend"): j.hud.carte_empreinte(v.apprend)
		await images(v.get("att", 26) if not v.get("ptero") else 14)
		if v.has("ecran"): j.hud.ecran = v.ecran; j.hud.sel = 3; await images(3)
		if v.has("haut"): j.cam.far = 500; j.set_process(false); j.cam.global_position = Vector3(0, v.haut, 95); j.cam.look_at(Vector3(0, 0, 6)); j.hud.visible = false; await images(3)
		await photo(n); j.set_process(true); j.hud.visible = true
	print("FPS ", Engine.get_frames_per_second()); get_tree().quit()
func images(n: int) -> void: for i in n: await get_tree().process_frame
func photo(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("res://../captures/%s.jpg" % n, 0.9); print("PHOTO ", n)
