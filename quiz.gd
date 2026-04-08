extends Control

var quiz_data = [
	{"q": "What does a RED light mean?", "i": "res://stop.jpg", "o": ["GO", "STOP", "DANCE", "RUN"], "a": 1},
	{"q": "Is it safe to play on the road?", "i": "", "o": ["YES", "NO", "SOMETIMES", "MAYBE"], "a": 1},
	{"q": "Where should you cross?", "i": "res://zebra.png", "o": ["BRIDGE", "ZEBRA CROSSING", "ANYWHERE", "CORNER"], "a": 1},
	{"q": "Hold a hand when crossing?", "i": "", "o": ["NEVER", "ALWAYS", "SOMETIMES", "IF TIRED"], "a": 1},
	{"q": "Wear this when cycling:", "i": "res://helmet.png", "o": ["HAT", "HELMET", "MASK", "GLASSES"], "a": 1},
	{"q": "What color means GO?", "i": "", "o": ["RED", "BLUE", "GREEN", "YELLOW"], "a": 2},
	{"q": "Look which way first?", "i": "", "o": ["RIGHT", "LEFT", "UP", "DOWN"], "a": 0},
	{"q": "Can you run across the road?", "i": "", "o": ["YES", "NO", "FAST", "ONLY IF LATE"], "a": 1},
	{"q": "Safe to cross behind a bus?", "i": "", "o": ["YES", "NO", "MAYBE", "IF QUIET"], "a": 1},
	{"q": "Walk on the...", "i": "", "o": ["ROAD", "SIDEWALK", "GRASS", "ROOF"], "a": 1}
]

var current_q = 0
var score = 0
var buttons = []
var label
var progress_label
var img_display
var feedback_overlay
var main_vbox
var quiz_card
var btn_style

# --- AUDIO NODES ---
var sound_correct : AudioStreamPlayer
var sound_wrong : AudioStreamPlayer
var sound_victory : AudioStreamPlayer 

func _ready():
	# 1. SETUP AUDIO NODES
	sound_correct = AudioStreamPlayer.new()
	if FileAccess.file_exists("res://sounds/correct.mp3"):
		sound_correct.stream = load("res://sounds/correct.mp3")
	sound_correct.volume_db = -30.0 
	add_child(sound_correct)
	
	sound_wrong = AudioStreamPlayer.new()
	if FileAccess.file_exists("res://sounds/wrong.mp3"):
		sound_wrong.stream = load("res://sounds/wrong.mp3")
	elif FileAccess.file_exists("res://wrong.mp3"):
		sound_wrong.stream = load("res://wrong.mp3")
	sound_wrong.volume_db = -30.0 
	add_child(sound_wrong)

	sound_victory = AudioStreamPlayer.new()
	if FileAccess.file_exists("res://sounds/victory.mp3"):
		sound_victory.stream = load("res://sounds/victory.mp3")
	sound_victory.volume_db = -10.0 # Celebration volume
	add_child(sound_victory)

	# 2. BACKGROUND SETUP
	var bg_texture = TextureRect.new()
	bg_texture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if FileAccess.file_exists("res://MainMenu.png"):
		bg_texture.texture = load("res://MainMenu.png") 
	bg_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg_texture)

	var dim = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.45)
	add_child(dim)

	feedback_overlay = ColorRect.new()
	feedback_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	feedback_overlay.color = Color(1, 1, 1, 0)
	feedback_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(feedback_overlay)

	# 3. UI LAYOUT
	var header = Panel.new()
	header.custom_minimum_size.y = 80
	header.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	add_child(header)

	progress_label = Label.new()
	progress_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	progress_label.position.y = 20
	progress_label.add_theme_font_size_override("font_size", 28)
	add_child(progress_label)

	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 30)
	center.add_child(main_vbox)

	quiz_card = PanelContainer.new()
	var cs = StyleBoxFlat.new()
	cs.bg_color = Color.WHITE
	cs.set_corner_radius_all(30)
	cs.set_content_margin_all(30)
	quiz_card.add_theme_stylebox_override("panel", cs)
	main_vbox.add_child(quiz_card)

	var card_vbox = VBoxContainer.new()
	card_vbox.custom_minimum_size = Vector2(700, 0)
	quiz_card.add_child(card_vbox)

	label = Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 34)
	label.add_theme_color_override("font_color", Color.BLACK)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_vbox.add_child(label)

	img_display = TextureRect.new()
	img_display.custom_minimum_size = Vector2(0, 250)
	img_display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img_display.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	card_vbox.add_child(img_display)

	var grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 20)
	main_vbox.add_child(grid)

	btn_style = StyleBoxFlat.new()
	btn_style.bg_color = Color.WHITE
	btn_style.set_corner_radius_all(40)
	btn_style.set_border_width_all(4)
	btn_style.border_color = Color(0.9, 0.9, 0.9)

	for i in range(4):
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(350, 90)
		btn.add_theme_font_size_override("font_size", 24)
		btn.add_theme_color_override("font_color", Color.BLACK)
		grid.add_child(btn)
		buttons.append(btn)
		btn.pressed.connect(_on_answer.bind(i))

	show_question()

func show_question():
	if current_q < quiz_data.size():
		progress_label.text = "⭐ QUESTION " + str(current_q + 1) + " / 10"
		var data = quiz_data[current_q]
		label.text = data["q"]
		label.add_theme_color_override("font_color", Color.BLACK) 
		
		if data["i"] != "" and FileAccess.file_exists(data["i"]):
			img_display.texture = load(data["i"])
			img_display.show()
		else:
			img_display.hide()
			
		for i in range(4):
			buttons[i].text = data["o"][i]
			buttons[i].disabled = false 
			var reset_style = btn_style.duplicate()
			reset_style.bg_color = Color.WHITE
			apply_style_to_button(buttons[i], reset_style)
	else:
		finish()

func apply_style_to_button(btn, style):
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_stylebox_override("hover", style)
	btn.add_theme_stylebox_override("pressed", style)
	btn.add_theme_stylebox_override("disabled", style)
	btn.add_theme_stylebox_override("focus", style)

func _on_answer(idx):
	var correct_idx = quiz_data[current_q]["a"]
	var is_correct = (idx == correct_idx)
	
	var green_style = btn_style.duplicate()
	green_style.bg_color = Color(0.2, 0.8, 0.2)
	
	var red_style = btn_style.duplicate()
	red_style.bg_color = Color(0.8, 0.2, 0.2)

	for b in buttons: b.disabled = true

	if is_correct:
		score += 1
		if sound_correct.stream: sound_correct.play()
		apply_style_to_button(buttons[idx], green_style)
		feedback_overlay.color = Color(0, 1, 0, 0.2)
	else:
		if sound_wrong.stream: sound_wrong.play()
		apply_style_to_button(buttons[idx], red_style)
		apply_style_to_button(buttons[correct_idx], green_style)
		label.text = "Whoopsy, wrong answer!"
		label.add_theme_color_override("font_color", Color.RED)
		feedback_overlay.color = Color(1, 0, 0, 0.2)

	create_tween().tween_property(feedback_overlay, "color:a", 0, 0.5)
	
	await get_tree().create_timer(1.5).timeout
	current_q += 1
	show_question()

func finish():
	if score >= 7:
		if sound_victory.stream: sound_victory.play()
	else:
		if sound_wrong.stream: sound_wrong.play()

	progress_label.hide()
	quiz_card.hide()
	for b in buttons: b.hide()

	var res_card = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color.WHITE
	style.set_corner_radius_all(30)
	style.set_content_margin_all(30)
	style.set_shadow_size(30)
	res_card.add_theme_stylebox_override("panel", style)
	main_vbox.add_child(res_card)

	var res_vbox = VBoxContainer.new()
	res_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	res_vbox.custom_minimum_size = Vector2(600, 450)
	res_vbox.add_theme_constant_override("separation", 20)
	res_card.add_child(res_vbox)

	# --- ANIMATED STAR HBOX ---
	var star_hbox = HBoxContainer.new()
	star_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	res_vbox.add_child(star_hbox)

	var star_count = 3 if score >= 9 else 2 if score >= 6 else 1
	
	for i in range(star_count):
		var s = Label.new()
		s.text = "⭐"
		s.add_theme_font_size_override("font_size", 80)
		s.pivot_offset = Vector2(40, 40)
		s.scale = Vector2(0, 0)
		star_hbox.add_child(s)
		
		var st = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		st.tween_property(s, "scale", Vector2(1.2, 1.2), 0.4).set_delay(i * 0.3)
		st.tween_property(s, "scale", Vector2(1.0, 1.0), 0.1)

	var vic = Label.new()
	vic.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vic.add_theme_font_size_override("font_size", 50)
	vic.add_theme_color_override("font_color", Color.BLACK)
	vic.text = "PERFECT!" if score == 10 else "GREAT JOB!" if score >= 7 else "KEEP TRYING!"
	res_vbox.add_child(vic)

	var sc = Label.new()
	sc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sc.add_theme_font_size_override("font_size", 90)
	sc.add_theme_color_override("font_color", Color(0.1, 0.5, 1.0))
	sc.text = str(score) + "/10"
	res_vbox.add_child(sc)

	var btn_hbox = HBoxContainer.new()
	btn_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_hbox.add_theme_constant_override("separation", 30)
	res_vbox.add_child(btn_hbox)

	var again = Button.new()
	again.text = " TRY AGAIN "
	again.custom_minimum_size = Vector2(220, 80)
	var bs = btn_style.duplicate()
	bs.bg_color = Color(0.1, 0.6, 0.2)
	again.add_theme_stylebox_override("normal", bs)
	again.add_theme_color_override("font_color", Color.WHITE)
	btn_hbox.add_child(again)
	again.pressed.connect(func(): get_tree().reload_current_scene())

	var home = Button.new()
	home.text = " MENU "
	home.custom_minimum_size = Vector2(220, 80)
	var gs = btn_style.duplicate()
	gs.bg_color = Color(0.4, 0.4, 0.4)
	home.add_theme_stylebox_override("normal", gs)
	home.add_theme_color_override("font_color", Color.WHITE)
	btn_hbox.add_child(home)
	home.pressed.connect(func(): get_tree().change_scene_to_file("res://main_menu.tscn"))

	# Result Card Animation
	res_card.modulate.a = 0
	res_card.scale = Vector2(0.5, 0.5)
	res_card.pivot_offset = Vector2(300, 225)
	
	var t = create_tween().set_parallel(true)
	t.tween_property(res_card, "modulate:a", 1.0, 0.5)
	t.tween_property(res_card, "scale", Vector2(1, 1), 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
