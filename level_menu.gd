extends Control

var unlocked_levels = 5 

func _ready():
	if has_node("/root/MusicController"):
		MusicController.play_music()

	self.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var bg = TextureRect.new()
	bg.texture = load("res://MainMenu.png") 
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.4)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)

	var main_center = CenterContainer.new()
	main_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(main_center)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 60)
	main_center.add_child(vbox)

	var title = Label.new()
	title.text = "LEVEL SELECTION"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.add_theme_constant_override("outline_size", 15)
	title.add_theme_color_override("font_outline_color", Color(0.2, 0.6, 1.0))
	vbox.add_child(title)

	var hbox = HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 30)
	vbox.add_child(hbox)

	for i in range(1, 6):
		var btn = Button.new()
		btn.text = str(i)
		btn.custom_minimum_size = Vector2(110, 110)
		
		var btn_style = StyleBoxFlat.new()
		btn_style.set_corner_radius_all(20)
		btn_style.set_border_width_all(5)
		btn_style.border_color = Color.WHITE
		
		if i <= unlocked_levels:
			btn_style.bg_color = Color(0.9, 0.9, 0.9) 
			btn.add_theme_color_override("font_color", Color.BLACK)
			btn.disabled = false
		else:
			btn_style.bg_color = Color(0.3, 0.3, 0.3) 
			btn.add_theme_color_override("font_color", Color.GRAY)
			btn.disabled = true
			
		btn.add_theme_stylebox_override("normal", btn_style)
		btn.add_theme_stylebox_override("hover", btn_style)
		btn.add_theme_font_size_override("font_size", 40)
		
		hbox.add_child(btn)
		btn.pressed.connect(_on_level_selected.bind(i))

	var back_btn = Button.new()
	back_btn.text = " < BACK "
	back_btn.position = Vector2(40, 40)
	back_btn.custom_minimum_size = Vector2(180, 80)
	back_btn.add_theme_font_size_override("font_size", 28)
	
	var back_style = StyleBoxFlat.new()
	back_style.bg_color = Color(0.8, 0.2, 0.2)
	back_style.set_corner_radius_all(15)
	back_style.set_border_width_all(4)
	back_style.border_color = Color.WHITE
	
	back_btn.add_theme_stylebox_override("normal", back_style)
	add_child(back_btn)
	back_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://main_menu.tscn"))

func _on_level_selected(number):
	if has_node("/root/MusicController"):
		MusicController.stop_music()

	if number == 1:
		get_tree().change_scene_to_file("res://world.tscn")
	elif number == 2:
		get_tree().change_scene_to_file("res://level_2.tscn")
	elif number == 3:
		get_tree().change_scene_to_file("res://level_3.tscn")
	elif number == 4:
		get_tree().change_scene_to_file("res://level_4.tscn")
	elif number == 5:
		get_tree().change_scene_to_file("res://level_5.tscn")
