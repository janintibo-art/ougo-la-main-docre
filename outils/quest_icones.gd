extends SceneTree
# les trois icones du casque, tirees de images/icone.svg (lance par quest.sh dans la copie)
func _init() -> void:
	var s := FileAccess.get_file_as_string("res://images/icone.svg"); var i := Image.new()
	i.load_svg_from_string(s, 192.0 / 256.0); i.save_png("res://icone_192.png")
	var fond := Image.create(432, 432, false, Image.FORMAT_RGBA8); fond.fill(Color("#ffb04a")); fond.save_png("res://icone_fond.png")
	var rx := RegEx.create_from_string("<rect[^>]*/>"); var d := Image.new(); d.load_svg_from_string(rx.sub(s, ""), 356.0 / 256.0); d.convert(Image.FORMAT_RGBA8)   # sans le carre : le casque decoupe lui-meme
	var a := Image.create(432, 432, false, Image.FORMAT_RGBA8); a.blit_rect(d, Rect2i(Vector2i.ZERO, d.get_size()), Vector2i(38, 38)); a.save_png("res://icone_devant.png"); print("ICONES"); quit()
