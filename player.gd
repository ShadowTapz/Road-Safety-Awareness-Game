extends Sprite2D

var speed = 300
var is_green_light = false 
var start_pos_x = 0 
var game_over = false

func _ready():
	start_pos_x = position.x
	
	# Try to find and hide the WinWindow at the start
	var win_win = find_node_in_world("WinWindow")
	if win_win:
		win_win.visible = false
	else:
		print("ERROR: Could not find WinWindow! Check the name in your scene tree.")

func _process(delta):
	if game_over: return

	# 1. MOVEMENT
	if Input.is_action_pressed("ui_right"):
		position.x += speed * delta
	if Input.is_action_pressed("ui_left"):
		position.x -= speed * delta
		
	# 2. THE SAFETY CHECK
	if position.x > -400 and position.x < 250:
		if is_green_light == false:
			position.x = start_pos_x
			print("Safety Tip: Wait for the green light!")

	# 3. THE WIN CONDITION
	if position.x > 550:
		show_win_screen()

func show_win_screen():
	if game_over: return
	game_over = true
	speed = 0
	
	var win_win = find_node_in_world("WinWindow")
	if win_win:
		win_win.visible = true
	
	var sound = find_node_in_world("WinSound")
	if sound:
		sound.play()

# --- TRAFFIC LIGHT LOGIC ---
func _on_button_pressed():
	print("Button clicked! Waiting 2 seconds...")
	await get_tree().create_timer(2.0).timeout
	
	is_green_light = true
	
	var red = find_node_in_world("RedLight")
	var green = find_node_in_world("GreenLight")
	
	if red: red.color = Color(0.2, 0.2, 0.2)
	if green: green.color = Color.GREEN
	
	if red == null or green == null:
		print("ERROR: Traffic lights not found! Are they named RedLight and GreenLight?")

# --- HELPER FUNCTION: Finds nodes anywhere in the level ---
func find_node_in_world(node_name):
	# This looks at the top level of your scene for the node
	return get_tree().current_scene.find_child(node_name, true, false)

# --- BUTTON SIGNALS ---
func _on_next_level_pressed():
	get_tree().change_scene_to_file("res://level_2.tscn")

func _on_exit_button_pressed():
	get_tree().change_scene_to_file("res://level_menu.tscn")
