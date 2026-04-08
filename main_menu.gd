extends Control

var level_menu_path = "res://level_menu.tscn"
var quiz_scene_path = "res://Quiz.tscn"

func _ready():
	# --- 1. START THE MUSIC ---
	# This triggers the global script you set up in the Autoload settings
	if has_node("/root/MusicController"):
		MusicController.play_music()

	# --- 2. CREATE THE BACKGROUND ---
	var background = TextureRect.new()
	background.texture = load("res://MainMenu.png") 
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(background)

	# --- 3. CREATE THE SIDE PANEL ---
	var side_panel = ColorRect.new()
	side_panel.color = Color(1, 1, 1, 0.4) 
	side_panel.custom_minimum_size.x = 420
	side_panel.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	add_child(side_panel)

	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 50)
	side_panel.add_child(vbox)

	# --- 4. CREATE THE TITLE ---
	var title = Label.new()
	title.text = "ROAD SAFETY\nAWARENESS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(1, 0.3, 0.2)) 
	title.add_theme_constant_override("outline_size", 15)
	title.add_theme_color_override("font_outline_color", Color.WHITE)
	vbox.add_child(title)

	# --- 5. CREATE THE PLAY BUTTON ---
	var play_style = StyleBoxFlat.new()
	play_style.bg_color = Color(0.2, 0.8, 0.4) 
	play_style.set_corner_radius_all(40) 
	play_style.set_border_width_all(6)
	play_style.border_color = Color.WHITE
	
	var play_btn = Button.new()
	play_btn.text = "PLAY"
	play_btn.custom_minimum_size = Vector2(300, 100)
	play_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play_btn.add_theme_stylebox_override("normal", play_style)
	play_btn.add_theme_font_size_override("font_size", 32)
	vbox.add_child(play_btn)
	
	play_btn.pressed.connect(_on_play_pressed)

	# --- 6. CREATE THE QUIZ BUTTON ---
	var quiz_style = play_style.duplicate()
	quiz_style.bg_color = Color(1, 0.7, 0) 
	
	var quiz_btn = Button.new()
	quiz_btn.text = "QUIZ"
	quiz_btn.custom_minimum_size = Vector2(300, 100)
	quiz_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	quiz_btn.add_theme_stylebox_override("normal", quiz_style)
	quiz_btn.add_theme_font_size_override("font_size", 32)
	vbox.add_child(quiz_btn)
	
	quiz_btn.pressed.connect(_on_quiz_pressed)


func _on_play_pressed():
	# We don't stop the music here because we want it to keep playing 
	# while the player is picking a level!
	var error = get_tree().change_scene_to_file(level_menu_path)
	if error != OK:
		print("Error: Could not find " + level_menu_path)

func _on_quiz_pressed():
	# You can choose to stop the music for the Quiz if you want
	if has_node("/root/MusicController"):
		MusicController.stop_music()
		
	var error = get_tree().change_scene_to_file(quiz_scene_path)
	if error != OK:
		print("Error: Could not find " + quiz_scene_path)
